package main

import (
	"encoding/json"
	"log"
	"net/http"
	"sync"

	"github.com/gorilla/websocket"
)

type Message struct {
	Type  string          `json:"type"`
	Room  string          `json:"room,omitempty"`
	Data  json.RawMessage `json:"data,omitempty"`
	Digit string          `json:"digit,omitempty"`
}

type Client struct {
	conn *websocket.Conn
	room string
	send chan []byte
}

var (
	upgrader = websocket.Upgrader{CheckOrigin: func(r *http.Request) bool { return true }}
	mu       sync.Mutex
	rooms    = map[string][]*Client{}
)

func write(c *Client, value any) {
	payload, err := json.Marshal(value)
	if err != nil {
		return
	}
	select {
	case c.send <- payload:
	default:
	}
}

func relay(c *Client, value any) {
	for _, other := range rooms[c.room] {
		if other != c {
			write(other, value)
		}
	}
}

func remove(c *Client) {
	mu.Lock()
	defer mu.Unlock()
	group := rooms[c.room]
	for i, member := range group {
		if member == c {
			rooms[c.room] = append(group[:i], group[i+1:]...)
			relay(c, map[string]any{"type": "peer_left"})
			break
		}
	}
	if len(rooms[c.room]) == 0 {
		delete(rooms, c.room)
	}
	close(c.send)
}

func serve(w http.ResponseWriter, r *http.Request) {
	conn, err := upgrader.Upgrade(w, r, nil)
	if err != nil {
		return
	}
	c := &Client{conn: conn, send: make(chan []byte, 32)}
	go func() {
		for payload := range c.send {
			if c.conn.WriteMessage(websocket.TextMessage, payload) != nil {
				return
			}
		}
	}()
	defer func() {
		if c.room != "" {
			remove(c)
		}
		c.conn.Close()
	}()

	for {
		_, raw, err := conn.ReadMessage()
		if err != nil {
			return
		}
		var msg Message
		if json.Unmarshal(raw, &msg) != nil {
			continue
		}
		switch msg.Type {
		case "join":
			if len(msg.Room) < 4 || len(msg.Room) > 12 {
				write(c, map[string]any{"type": "error", "message": "Invalid room code"})
				continue
			}
			mu.Lock()
			c.room = msg.Room
			group := rooms[c.room]
			if len(group) >= 2 {
				c.room = ""
				mu.Unlock()
				write(c, map[string]any{"type": "room_full"})
				continue
			}
			rooms[c.room] = append(group, c)
			if len(group) == 0 {
				write(c, map[string]any{"type": "waiting"})
			} else {
				write(group[0], map[string]any{"type": "paired", "initiator": true})
				write(c, map[string]any{"type": "paired", "initiator": false})
			}
			mu.Unlock()
		case "signal":
			mu.Lock()
			relay(c, map[string]any{"type": "signal", "data": msg.Data})
			mu.Unlock()
		case "keypad":
			if len(msg.Digit) == 1 {
				mu.Lock()
				relay(c, map[string]any{"type": "keypad", "digit": msg.Digit})
				mu.Unlock()
			}
		case "leave":
			return
		}
	}
}

func main() {
	http.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		w.Write([]byte("ok"))
	})
	http.HandleFunc("/ws", serve)
	log.Printf("Instant Dial signaling server listening on :8080")
	log.Fatal(http.ListenAndServe(":8080", nil))
}
