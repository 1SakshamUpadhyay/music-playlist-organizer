#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_SONGS 100

typedef struct {
    char title[50];
    char genre[20];
    int popularity;
    int length; // in seconds
} Song;

Song playlist[MAX_SONGS];
int songCount = 0;

// Quick Sort by Popularity (Descending)
void quickSort(Song arr[], int low, int high) {
    if (low < high) {
        int pivot = arr[high].popularity;
        int i = low - 1;
        for (int j = low; j < high; j++) {
            if (arr[j].popularity >= pivot) {
                i++;
                Song temp = arr[i];
                arr[i] = arr[j];
                arr[j] = temp;
            }
        }
        Song temp = arr[i + 1];
        arr[i + 1] = arr[high];
        arr[high] = temp;
        int pi = i + 1;
        quickSort(arr, low, pi - 1);
        quickSort(arr, pi + 1, high);
    }
}

// Insertion Sort by Song Length (Ascending)
void insertionSort(Song arr[], int n) {
    for (int i = 1; i < n; i++) {
        Song key = arr[i];
        int j = i - 1;
        while (j >= 0 && arr[j].length > key.length) {
            arr[j + 1] = arr[j];
            j--;
        }
        arr[j + 1] = key;
    }
}

// Display Playlist
void displayPlaylist() {
    printf("\n🎵 MUSIC PLAYLIST 🎵\n");
    for (int i = 0; i < songCount; i++) {
        printf("%d. %s | Genre: %s | Popularity: %d | Length: %d sec\n",
               i + 1, playlist[i].title, playlist[i].genre,
               playlist[i].popularity, playlist[i].length);
    }
}

// Add Song
void addSong() {
    if (songCount >= MAX_SONGS) {
        printf("⚠ Playlist is full!\n");
        return;
    }
    printf("Enter song title: ");
    scanf("%s", playlist[songCount].title);
    printf("Enter genre: ");
    scanf("%s", playlist[songCount].genre);
    printf("Enter popularity (1-100): ");
    scanf("%d", &playlist[songCount].popularity);
    printf("Enter length (seconds): ");
    scanf("%d", &playlist[songCount].length);
    songCount++;
    printf("✅ Song added successfully!\n");
}

// Export Playlist to JSON (for Web)
void exportPlaylistToJSON() {
    FILE *fp = fopen("../web/playlist.json", "w");
    if (fp == NULL) {
        printf("❌ Error: Unable to create playlist.json\n");
        return;
    }

    fprintf(fp, "[\n");
    for (int i = 0; i < songCount; i++) {
        fprintf(fp,
            "  {\"title\": \"%s\", \"genre\": \"%s\", \"popularity\": %d, \"length\": %d}%s\n",
            playlist[i].title, playlist[i].genre, playlist[i].popularity,
            playlist[i].length, (i < songCount - 1) ? "," : "");
    }
    fprintf(fp, "]\n");
    fclose(fp);

    printf("✅ Playlist exported to playlist.json successfully!\n");
}

int main() {
    int choice;
    while (1) {
        printf("\n🎼 Music Playlist Organizer\n");
        printf("1. Add Song\n2. Sort by Popularity\n3. Sort by Length\n4. Display Playlist\n5. Exit\n6. Export Playlist to JSON\nChoose an option: ");
        scanf("%d", &choice);

        switch (choice) {
            case 1:
                addSong();
                break;
            case 2:
                quickSort(playlist, 0, songCount - 1);
                printf("✅ Playlist sorted by Popularity!\n");
                break;
            case 3:
                insertionSort(playlist, songCount);
                printf("✅ Playlist sorted by Length!\n");
                break;
            case 4:
                displayPlaylist();
                break;
            case 5:
                printf("👋 Exiting...\n");
                return 0;
            case 6:
                exportPlaylistToJSON();
                break;
            default:
                printf("❌ Invalid choice! Try again.\n");
        }
    }
    return 0;
}
