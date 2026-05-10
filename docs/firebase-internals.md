# Firebase Internals Overview

**Firebase Client‑to‑Backend Flow (high‑level internals)**

1. **SDK initialization**
   ```js
   firebase.initializeApp({ apiKey, authDomain, projectId, ... })
   ```
   The SDK reads the project’s configuration and creates a **Google‑issued ID token** (via Firebase Auth) that will be attached to every request.

2. **Authentication token**
   * The token is a JWT signed by Google and contains the user’s UID, issued‑at time, expiration, and optional custom claims.
   * The SDK auto‑refreshes the token before it expires and includes it in the `Authorization: Bearer <token>` header for every call.

3. **Persistent connection**
   * **Realtime Database** – opens a **WebSocket** (fallback to long‑polling) to `*.firebaseio.com`. The socket stays open for the lifetime of the app, allowing low‑latency push‑updates.
   * **Cloud Firestore** – uses **gRPC** with a bidirectional streaming channel (HTTP/2). Mobile SDKs use protobuf‑encoded messages; the web SDK falls back to WebSockets with the same streaming semantics.

4. **Write path (client → server)**
   1. App calls `set()`, `update()`, `add()`, etc.
   2. The SDK serializes the data:
      * Realtime DB → JSON payload.
      * Firestore → Protobuf (document fields, field types).
   3. The payload, together with the auth token and the target **document/node path**, is sent over the open stream.
   4. Server‑side **security rules** are evaluated **per request** using the token’s UID and any custom claims.
   5. If authorized, the backend writes the data to the durable store:
      * Realtime DB → Google Bigtable (key‑value).
      * Firestore → Google Spanner‑based document store, with automatic multi‑region replication.
   6. The server acknowledges the write (success/failure) on the same stream; the SDK resolves the promise.

5. **Read/Listen path (server → client)**
   1. The app registers a listener (`on('value')`, `onSnapshot()`).
   2. The SDK sends a **subscription request** over the stream that includes the query (path, filters, order).
   3. The server evaluates the query, applies indexes, and streams **initial snapshot** followed by **incremental update messages** whenever the underlying data changes.
   4. Updates arrive in the same WebSocket/gRPC channel, are deserialized, and the SDK invokes the registered callback.

6. **Offline handling**
   * The SDK keeps a local cache (in‑memory + optional IndexedDB/SQLite).
   * Writes performed while offline are **queued** locally, tagged with a mutation ID.
   * Once the connection is restored, the queue is replayed; the server returns a final acknowledgement for each mutation, allowing the SDK to resolve pending promises.
   * Conflict resolution follows **last‑write‑wins** semantics (Firestore) or server‑side merges (Realtime DB).

7. **Scaling & replication**
   * Each project lives in a **region** (or multi‑region) with Google’s data‑center fabric.
   * Writes are coordinated across replicas using Paxos‑style consensus, providing strong consistency for Firestore and eventual consistency for Realtime DB.
   * Automatic sharding distributes documents/keys across many storage nodes, enabling horizontal scaling without user‑visible limits.

8. **Extensions (Cloud Functions, Storage, etc.)**
   * Server‑side Cloud Functions can be triggered by database changes. They run in a managed GCP environment and receive the same security‑context token if they act on behalf of a user.
   * Files uploaded to Firebase Storage are stored in Cloud Storage buckets; the SDK sends a signed upload URL that the client uses via HTTP PUT/POST.

**Summary** – A Firebase client keeps a long‑lived, authenticated streaming channel (WebSocket or gRPC). Writes are serialized, authorized by security rules, and persisted to Google’s backend stores. Reads are served via subscription streams that push incremental updates. Offline caching and automatic replay make the experience seamless, while Google’s distributed infrastructure handles scaling, replication, and durability.
