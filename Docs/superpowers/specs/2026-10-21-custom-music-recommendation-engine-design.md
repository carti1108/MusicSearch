# Custom Music Recommendation Engine Design Document

## 1. Intent & The Why

### Background
The current `MusicSearch` iOS application relies on external Last.fm APIs (`track.getsimilar`, `tag.gettoptracks`) for its two core discovery features:
1. **Seed Track Digging (`MusicDigging`)**: Continuously finding tracks similar to a user-selected song.
2. **Weather-based Recommendation (`WeatherRecommendation`)**: Recommending tracks based on current localized weather.

### The Problem
- **Predictable & Repetitive Recommendations**: Last.fm's similarity and top track APIs heavily bias toward globally popular songs and coarse tags, leading to a "more of the same" feeling for users seeking fresh, nuanced discoveries.
- **API Limitations**: Spotify's audio-feature-based recommendation API (`/v1/recommendations`) is deprecated and restricted for new developers.
- **Portfolio & Technical Goal**: The user wants to build an end-to-end, custom recommendation engine from scratch to demonstrate algorithm design capabilities (vector similarity, weighted tag scoring, anti-popularity filtering) paired with modern AI (Gemini free tier) for contextual mood interpretation, maintaining a zero-cost budget for personal portfolio presentation.

---

## 2. Goals, Non-Goals & Anti-Goals

### Goals
- **G1. Custom Algorithmic Engine**: Design and implement a content-based recommendation algorithm leveraging sub-genre and mood/vibe tags using vector space modeling (TF-IDF / Cosine Similarity) and novelty scoring.
- **G2. Zero-Cost Local Backend**: Build a lightweight Python (FastAPI) recommendation service running locally (`localhost:8000`), requiring zero cloud hosting costs.
- **G3. Free Music Metadata Corpus**: Ingest a curated, open-source dataset (e.g., Kaggle Spotify & Last.fm track metadata, ~30,000–50,000 songs) into local SQLite with rich subgenres, mood keywords, and popularity metrics.
- **G4. Contextual AI Expansion**: Integrate Google Gemini API (Free Tier) to translate unstructured context (weather conditions, subtle emotional descriptions) into rich acoustic and subgenre query vectors.
- **G5. iOS App Integration**: Connect `MusicSearch`'s existing features (`MusicDigging`, `WeatherRecommendation`) to the custom recommendation service with graceful fallback to Last.fm if the local engine is offline.

### Non-Goals
- Hosting a paid production cloud backend (AWS/GCP/Kubernetes).
- Hosting or streaming full audio files (playable deep-links / previews via Spotify or web URLs remain handled by existing Spotify/Last.fm services).
- Complex collaborative filtering across multiple real-time registered user accounts.

### Anti-Goals
- Recommending tracks solely based on BPM (which fails to guarantee similar mood/vibe).
- Surfacing only the top mainstream hits of an artist (defeating the purpose of digging).
- Requiring any paid third-party APIs or infrastructure subscriptions.

---

## 3. System Architecture & Component Design

```
+-----------------------------------------------------------+
|                      iOS Client                           |
|  +--------------------+       +------------------------+  |
|  |    MusicDigging    |       | WeatherRecommendation  |  |
|  +---------+----------+       +-----------+------------+  |
|            |                              |               |
|            v                              v               |
|  +-----------------------------------------------------+  |
|  |     Custom Recommendation Client (with Fallback)    |  |
+------------------------------+----------------------------+
                               | HTTP (localhost:8000)
                               v
+-----------------------------------------------------------+
|          Python Recommendation Engine (FastAPI)           |
|                                                           |
|  +-----------------------------------------------------+  |
|  |  AI Context Expander (Google Gemini Flash API - Free)|  |
|  +---------------------------+-------------------------+  |
|                              | Prompt-to-Tags             |
|                              v                            |
|  +-----------------------------------------------------+  |
|  |   Multi-Dimensional Vector Scorer & Re-Ranker       |  |
|  |   - TF-IDF / Tag Cosine Similarity                  |  |
|  |   - Novelty / Popularity Penalty Weighting          |  |
|  +---------------------------+-------------------------+  |
|                              | Vector Search              |
|                              v                            |
|  +-----------------------------------------------------+  |
|  |     Local Track Metadata DB (SQLite / 30k-50k tracks)|  |
|  +-----------------------------------------------------+  |
+-----------------------------------------------------------+
```

### 3.1. Recommendation Engine (Python / FastAPI)
- **Framework**: FastAPI + Uvicorn for asynchronous, low-latency REST endpoints.
- **Database**: SQLite containing indexed tracks:
  - Schema: `id`, `title`, `artist`, `subgenres` (JSON/text), `mood_tags` (JSON/text), `popularity` (0-100), `spotify_id`, `album_image_url`.
- **Vector Space & Similarity**:
  - Combined feature string: `[subgenres] * 2 + [mood_tags] + [artist_tags]`.
  - Scikit-learn `TfidfVectorizer` (or fast dense embeddings) pre-fitted across the corpus.
  - Cosine similarity between seed track vector $V_{seed}$ and candidate vectors $V_i$.
- **Anti-Popularity (Novelty) Scoring**:
  $$\text{FinalScore}(i) = \text{CosineSim}(V_{\text{seed}}, V_i) \times \left(1 - \lambda \cdot \frac{\text{Popularity}_i}{100}\right)$$
  (where $\lambda \in [0.1, 0.3]$ balances familiar relevance with fresh underground gems).
- **Gemini Free AI Mood Expander**:
  - Maps weather input (e.g., `"Rainy", 15°C, evening`) to weighted musical keywords (e.g., `["dream pop", "melancholic", "ambient guitar", "lo-fi indie", "chillhop"]`).
  - Converts keywords into the query vector for searching the SQLite corpus.

### 3.2. API Specifications
- `POST /api/recommend/seed`
  - Request: `{"title": "Track Title", "artist": "Artist Name", "limit": 20, "novelty_bias": 0.2}`
  - Response: `{"tracks": [...], "seed_tags": [...], "execution_time_ms": 12.4}`
- `POST /api/recommend/weather`
  - Request: `{"condition": "Rainy", "temperature": 15.0, "time_of_day": "night", "limit": 20}`
  - Response: `{"tracks": [...], "inferred_mood": "...", "execution_time_ms": 85.1}`
- `GET /health`
  - Returns engine status and corpus size.

### 3.3. iOS Client Integration (`MusicSearch`)
- **New Infrastructure Component**: `LocalRecommendationAPI` conforming to `Requestable`.
- **Repository Strategy**:
  - `TrackRepositoryImpl` & `WeatherRepositoryImpl` (or dedicated UseCase interceptor) attempts to query `LocalRecommendationAPI`.
  - **Graceful Fallback**: If the local server is unreachable (connection refused / timeout), automatically fall back to existing Last.fm API logic. This ensures the iOS app remains fully operational even if the Python server is stopped.

---

## 4. Constraints & Environment

- **Budget**: 0 KRW (Free tier Gemini API + open dataset + local execution).
- **Environment**: macOS / Windows local host, iOS Simulator (or physical device on same Wi-Fi).
- **Tooling**:
  - Python 3.10+ (FastAPI, scikit-learn, sqlite3, google-genai).
  - iOS: Swift 6, Tuist, ComposableArchitecture / MicroRIBs.

---

## 5. What's Left to the Builder

- Exact dataset selection (e.g., Spotify 30k/160k Kaggle dataset or Last.fm tagged corpus).
- Tuning of default novelty penalty weight $\lambda$.
- Setup script (`setup_db.py`) to parse CSV into SQLite and build pre-computed index matrices.
- Configuration in iOS for switching backend IP between `localhost` (Simulator) and LAN IP (Device).
