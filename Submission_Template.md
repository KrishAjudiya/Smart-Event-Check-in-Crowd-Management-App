# Smart Event Check-in & Crowd Management App
**Student ID:** [Enter your Student ID here]

---

## 1. Screenshots of UI Screens

*(Insert your screenshots here)*

**Screen 1: Event Setup**
[Insert Screenshot]

**Screen 2: Dashboard (Live Attendance Overview)**
[Insert Screenshot]

**Screen 3: Check-in (QR + Manual Entry)**
[Insert Screenshot]

**Screen 4: Logs / Search Screen**
[Insert Screenshot]

---

## 2. Brief Explanation of Features Implemented

*   **Offline-First Architecture**: The app uses Hive local storage to ensure uninterrupted functionality. Check-ins are stored locally and instantly reflected in the UI, even without internet access.
*   **Seamless Cloud Sync**: Integrated the `connectivity_plus` package to monitor network state. Check-ins made offline are queued and automatically pushed to the cloud once the connection is restored.
*   **Dual Check-In System**: Supports both QR code scanning (via `mobile_scanner`) and manual Participant ID/Name entry with robust error handling to prevent duplicate entries and enforce capacity limits.
*   **Real-Time Crowd Monitoring Dashboard**: A dynamic dashboard provides live visual feedback on capacity status (Safe / Moderate / Full) with animated progress indicators, using Riverpod for real-time state management.
*   **Data Export**: Features a searchable logs screen with an integrated CSV export function (`csv` and `file_saver` packages) for easy post-event analysis.

---

## 3. Future Scope

*   **Peer-to-Peer (P2P) Synchronization**: Implementing offline multi-device syncing using Bluetooth/Wi-Fi Direct for large venues with zero internet connectivity.
*   **Advanced Analytics & Heatmaps**: Integrating advanced data visualization to determine peak check-in times and physical entry point congestion.
*   **Secure QR Architecture**: Adopting JWT-signed QR codes to eliminate the possibility of individuals spoofing or generating fake entry passes.
*   **Automated Cloud Backups**: Deploying a robust Firebase Cloud Firestore backend for continuous background syncing and multi-admin collaboration.

---

## 4. Conclusion

The Smart Event Check-in App effectively solves the classic event management problem of long queues, duplicate entries, and a lack of real-time capacity tracking. By utilizing Flutter's powerful UI toolkit alongside Riverpod and Hive, the application delivers a seamless, high-performance, and offline-resilient experience. It empowers organizers to manage event traffic efficiently and safely, ensuring compliance with venue capacity constraints while providing actionable real-time insights.
