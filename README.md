# 🎵 Music Playlist Organizer

A simple **Music Playlist Organizer** built using **C, HTML, CSS, and JavaScript**.  
It allows users to **add songs**, **sort them by popularity or length**, and **view the playlist** through a clean web interface.

---

## ⚙️ Features
- Add and manage songs (title, genre, popularity, length)
- Sort by:
  - **Popularity** → Quick Sort (Descending)
  - **Length** → Insertion Sort (Ascending)
- Export playlist to `playlist.json`
- Interactive web interface using HTML/CSS/JS

---

## 🧩 Project Structure
music-playlist-organizer/

├── src/

│ └── playlist.c # Backend logic

└── web/

├── index.html # Frontend page

├── style.css # Styling

├── script.js # Loads playlist.json

└── playlist.json # Generated output

## 🚀 How to Run

### ▶ Backend (C Program)

1. Open the terminal in VS Code  
2. Navigate to the `src` folder:
   cd src
   
If the program is not compiled yet, compile it first:

gcc playlist.c -o playlist

Run the program:

./playlist       # On Linux/Mac

.\playlist.exe   # On Windows

🌐 Frontend (Web UI)

Go to /web

Open index.html in Live Server

Click “Refresh Playlist” to update after export

💻 Tech Stack

C – Core program logic & sorting

HTML/CSS/JavaScript – Web visualization

JSON – Data exchange between C and web
