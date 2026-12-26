package main

import (
	"embed"
	"fmt"
	"io/fs"
	"net"
	"net/http"
	"os/exec"
	"runtime"
	"time"
)

//go:embed web
var files embed.FS

const addr = "127.0.0.1:47821" // fixed port keeps the saved checkmarks between runs

func open() {
	if runtime.GOOS == "windows" {
		exec.Command("rundll32", "url.dll,FileProtocolHandler", "http://"+addr+"/").Start()
	}
}

func main() {
	l, err := net.Listen("tcp", addr)
	if err != nil { // already running
		open()
		return
	}
	web, _ := fs.Sub(files, "web")
	fmt.Println("freevpn открыт в браузере: http://" + addr)
	fmt.Println("Не закрывай это окно, пока пользуешься. Чтобы выйти, закрой его.")
	open()
	s := &http.Server{Handler: http.FileServer(http.FS(web)), ReadHeaderTimeout: 10 * time.Second}
	fmt.Println(s.Serve(l))
}
