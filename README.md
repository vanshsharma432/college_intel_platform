# College Intelligence Platform
## For First Generation 

## 📖 Overview
First-generation college students refers to students without any kind of family background in the particular domain. Such students often face a unique set of challenges. They consistently underperform not due to a lack of ability, but rather a lack of access to the *institutional knowledge* that privileged peers inherit informally. 

This platform aims to democratize access to this "invisible curriculum" by providing a college-specific space where verified seniors can share actionable, time-sensitive intelligence with freshers.

## ⚠️ The Problem: The "Invisible Curriculum"
Many critical aspects of college success are completely undocumented:
* Scholarship portals closing without grace periods.
* Professors only giving recommendations to students who attend office hours.
* High-placement clubs recruiting exclusively through closed, informal networks.

These unwritten rules determine outcomes, yet nobody documents them. First-generation students often find out about these opportunities after the window has closed.

## 💡 The Solution
We are building a college-specific web/mobile platform where *verified seniors contribute actionable, time-sensitive intelligence*. 

Contributions are peer-verified, categorized by college, branch, and urgency, ensuring freshers receive *proactive nudges* before the window closes, not after.

## ✨ Key Features & Deliverables

- *📝 Structured Tip-Submission System:* A guided interface for seniors to easily input deadlines with real context, faculty preferences, hidden recruiting pipelines, and unspoken department norms.
- *✅ Peer-Verification & Credibility Scoring:* A community-driven layer to ensure the accuracy and reliability of the intelligence shared. Seniors build reputation through helpful contributions.
- *🎯 Targeted Intelligence Feeds:* College-specific(Future) and branch-tagged feeds so students only see the information relevant to their specific academic path.
- *🔔 Smart Notification Engine:* A proactive system integrated with the academic calendar that surfaces critical intel and sends nudges to freshers ahead of important deadlines.

## 🛠️ Proposed Tech Stack
* *Frontend (Web/Mobile):* Flutter
* *Backend:* FastAPI(for AI models) and Firebase
* *Database:* Firebase;'s Firestore (to handle structured relational data like users, colleges, branches, and posts)

## Approach

### User Classification Engine
Upon registering, users can choose one of the three types of users that use this platform:-

- Student (First-Gen Fresher/Sophomore): Overwhelmed, doesn't know what they don't know, needs high-signal alerts, not just another cluttered forum.
- Contributor (Verified Senior/Alum): Busy, needs a frictionless way to share knowledge quickly, motivated by altruism, building a legacy, or gamified rewards.
- The Moderator (Peer-Verifier): Ensures the information is accurate and not toxic or outdated or any kind of spam.

The users' credentials (Official college email id) are verified during registration using a machine learning model, along with CNN based ID card verification. Successfully registered/logged in users are directed to their respective dashboards based on their type. To become a moderator, the users' request must be accepted by any other moderator present on the platform, and then only such user can login as moderator. Else, he/she remains logged in as a student.

### Structured Information

- Tagged posts (Department/Branch, Urgency/Deadline Date, and Context) with marked urgency for easy UI navigation.
- Upvoting/Downvoting system with higher preference for seniors (High Confidence tag).
- Allow users to flag outdated information ("This deadline passed" or "This professor left").

### Proactive Notification System

Branch specific notification system with alerts generated 24 hours before expiry of any opportunity

### Perks for Seniors

Seniors receive certificates, small perks (such as free software subscriptions, generally given to campus students) and various other vouchers upon successful contributions.