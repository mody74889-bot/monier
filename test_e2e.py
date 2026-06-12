import urllib.request
import urllib.parse
import json

BASE_URL = "http://localhost:8000/api"

def make_request(path, method="GET", data=None):
    url = f"{BASE_URL}{path}"
    headers = {"Content-Type": "application/json"}
    req_data = None
    if data:
        req_data = json.dumps(data).encode("utf-8")
    
    req = urllib.request.Request(url, data=req_data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req) as res:
            return res.status, json.loads(res.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        body = e.read().decode("utf-8")
        try:
            parsed_body = json.loads(body)
        except:
            parsed_body = body
        return e.code, parsed_body
    except Exception as e:
        return 0, str(e)

def run_tests():
    print(">>> Starting End-to-End API Integration Verification...")
    
    # ── 1. Create Album ──
    print("\n[TEST] 1. Creating a new Album...")
    album_payload = {
        "title": "E2E Album Title",
        "artist": "Mohamed Mounir",
        "year": "2026",
        "cover_image": "http://example.com/cover.jpg",
        "description": "Test Album description",
        "youtube_url": "https://youtube.com/watch?v=album"
    }
    status, res = make_request("/albums", "POST", album_payload)
    assert status == 200, f"Expected 200, got {status}: {res}"
    album_id = res["id"]
    print(f"PASS: Album created successfully with ID: {album_id}")
    
    # ── 2. Add Song to Album ──
    print("\n[TEST] 2. Adding a song to the created Album...")
    song_payload = {
        "album_id": album_id,
        "title": "Album Song Title",
        "track_number": 1,
        "duration": "04:20",
        "lyrics": "Song lyrics here",
        "meaning": "Song meaning here",
        "youtube_url": "https://youtube.com/watch?v=song"
    }
    status, res = make_request(f"/albums/{album_id}/songs", "POST", song_payload)
    assert status == 200, f"Expected 200, got {status}: {res}"
    song_id = res["id"]
    print(f"PASS: Album song added successfully with ID: {song_id}")

    # ── 3. Fetch Album with Songs ──
    print("\n[TEST] 3. Retrieving Album details with songs...")
    status, res = make_request(f"/albums")
    assert status == 200, f"Expected 200, got {status}: {res}"
    found = False
    for album in res:
        if album["id"] == album_id:
            assert len(album["songs"]) > 0, "Album should contain the added song"
            assert album["songs"][0]["title"] == "Album Song Title"
            found = True
            break
    assert found, "Created album not found in list"
    print("PASS: Album and its songs retrieved and verified successfully!")

    # ── 4. Create Photo ──
    print("\n[TEST] 4. Creating a Photo entry...")
    photo_payload = {
        "title": "Historical Photo",
        "image_url": "http://example.com/photo.jpg",
        "occasion": "Mounir Nubian Concert",
        "year": "2026",
        "description": "Test concert photo description"
    }
    status, res = make_request("/photos", "POST", photo_payload)
    assert status == 200, f"Expected 200, got {status}: {res}"
    photo_id = res["id"]
    print(f"PASS: Photo created with ID: {photo_id}")

    # ── 5. Create Interview ──
    print("\n[TEST] 5. Creating an Interview entry...")
    interview_payload = {
        "title": "TV Interview 2026",
        "guest_name": "Mohamed Mounir",
        "year": "2026",
        "youtube_url": "https://youtube.com/watch?v=interview",
        "transcript": "Full interview transcript details...",
        "duration": "45:00"
    }
    status, res = make_request("/interviews", "POST", interview_payload)
    assert status == 200, f"Expected 200, got {status}: {res}"
    interview_id = res["id"]
    print(f"PASS: Interview created with ID: {interview_id}")

    # ── 6. Create Biography Phase ──
    print("\n[TEST] 6. Creating a Biography stage...")
    bio_payload = {
        "title": "The Beginnings Phase",
        "life_stage": "Early Life",
        "content": "Detailed musical beginnings of Mohamed Mounir in the late 70s...",
        "image_url": "http://example.com/bio.jpg",
        "year_from": "1977",
        "year_to": "1981",
        "order": 1
    }
    status, res = make_request("/biography", "POST", bio_payload)
    assert status == 200, f"Expected 200, got {status}: {res}"
    bio_id = res["id"]
    print(f"PASS: Biography stage created with ID: {bio_id}")

    # ── 7. Create Single Song ──
    print("\n[TEST] 7. Creating a Single Song...")
    single_payload = {
        "title": "Single Song Title",
        "artist": "Mohamed Mounir",
        "year": "2026",
        "duration": "03:45",
        "youtube_url": "https://youtube.com/watch?v=single",
        "lyrics": "Single song lyrics...",
        "meaning": "Single song meaning..."
    }
    status, res = make_request("/songs", "POST", single_payload)
    assert status == 200, f"Expected 200, got {status}: {res}"
    single_id = res["id"]
    print(f"PASS: Single Song created with ID: {single_id}")

    # ── 8. Create Clip ──
    print("\n[TEST] 8. Creating a Music Clip...")
    clip_payload = {
        "title": "New Music Clip 2026",
        "youtube_url": "https://youtube.com/watch?v=clip",
        "thumbnail": "http://example.com/clip_thumb.jpg",
        "description": "Music clip description",
        "duration": "05:10",
        "year": "2026"
    }
    status, res = make_request("/clips", "POST", clip_payload)
    assert status == 200, f"Expected 200, got {status}: {res}"
    clip_id = res["id"]
    print(f"PASS: Clip created with ID: {clip_id}")

    # ── 9. Clean up created test items ──
    print("\n[TEST] 9. Cleaning up test items (Delete CRUD operations)...")
    
    # Delete Album song
    status, _ = make_request(f"/album-songs/{song_id}", "DELETE")
    assert status in [200, 204]
    # Delete Album
    status, _ = make_request(f"/albums/{album_id}", "DELETE")
    assert status in [200, 204]
    # Delete Photo
    status, _ = make_request(f"/photos/{photo_id}", "DELETE")
    assert status in [200, 204]
    # Delete Interview
    status, _ = make_request(f"/interviews/{interview_id}", "DELETE")
    assert status in [200, 204]
    # Delete Biography
    status, _ = make_request(f"/biography/{bio_id}", "DELETE")
    assert status in [200, 204]
    # Delete Single
    status, _ = make_request(f"/songs/{single_id}", "DELETE")
    assert status in [200, 204]
    # Delete Clip
    status, _ = make_request(f"/clips/{clip_id}", "DELETE")
    assert status in [200, 204]

    print("PASS: All items deleted successfully. Cleanup complete!")
    print("\n=======================================================")
    print("ALL E2E INTEGRATION TESTS PASSED SUCCESSFULLY!")
    print("=======================================================")

if __name__ == "__main__":
    run_tests()
