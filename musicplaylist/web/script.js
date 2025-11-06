document.addEventListener("DOMContentLoaded", () => {
  const tableBody = document.querySelector("#playlistTable tbody");
  const refreshBtn = document.getElementById("refreshBtn");

  function loadPlaylist() {
    fetch("playlist.json")
      .then(response => {
        if (!response.ok) throw new Error("File not found");
        return response.json();
      })
      .then(data => {
        tableBody.innerHTML = "";
        data.forEach((song, index) => {
          const row = document.createElement("tr");
          row.innerHTML = `
            <td>${index + 1}</td>
            <td>${song.title}</td>
            <td>${song.genre}</td>
            <td>${song.popularity}</td>
            <td>${song.length}</td>
          `;
          tableBody.appendChild(row);
        });
      })
      .catch(error => {
        tableBody.innerHTML = `
          <tr><td colspan="5">⚠ Unable to load playlist.json. Run the C program and export it first.</td></tr>
        `;
        console.error(error);
      });
  }

  refreshBtn.addEventListener("click", loadPlaylist);
  loadPlaylist();
});
