# KrushiMitra Verification, Alert & Escalation System

This repository contains my contribution to the **KrushiMitra Hackathon Prototype**, which won **1st place at the Loop Hackathon 2026**.

The components implemented here focus on helping farmers verify documents, track scheme deadlines, and escalate issues through automated assistance.

The system integrates **mobile OCR, backend automation workflows, and communication services** to simplify the government scheme application process for farmers.

---

## Features

### OCR-Based Document Verification

Farmers can upload government documents through the mobile application.  
The system extracts text using **Google ML Kit OCR** on the device and sends the extracted content to the backend verification service.

The verification workflow analyzes the text and determines whether the uploaded document belongs to an approved category such as:

- Aadhaar Card  
- Land Record (7/12, Satbara)  
- Farmer Certificate  
- PAN Card  
- Income Certificate  
- Domicile Certificate  
- Ration Card  
- Bank Passbook

This helps reduce manual verification effort and ensures that only valid documents are processed.

---

### Scheme Deadline Notification System

Farmers often miss government scheme benefits because they are unaware of application deadlines.

To solve this problem, the system includes an automated alert mechanism.

Users can save schemes they are interested in, and the system sends reminders when application deadlines approach.

Notifications are delivered through:

- SMS alerts using **Twilio**
- In-app reminders within the mobile application

This ensures that farmers receive timely notifications and can apply before deadlines.

---

### AI Escalation Agent

If a farmer faces issues with a scheme application, document verification, or eligibility status, the system provides an **AI-powered escalation mechanism**.

Users can trigger escalation directly from the application when they encounter a problem. Once escalation is initiated, an automated workflow is activated.

The system uses a **voice agent powered by Vapi** to automatically place a call to the relevant **help center or authority** associated with the scheme.

During the call, the agent communicates the issue context such as:

- Scheme name
- Application issue
- Document verification problems

The voice agent then interacts with the help center to assist in resolving the issue or guiding the farmer on the next steps required to complete the application.

This feature helps farmers overcome barriers caused by complex application processes and reduces the need for manual follow-ups.

The escalation workflow is implemented using:

- **Vapi Voice Assistant**
- **Twilio phone integration**
- **Webhook-driven backend automation using n8n**
---

## System Architecture

```

Flutter Mobile App
│
│ OCR (Google ML Kit)
▼
Extracted Document Text
│
│ Webhook Request
▼
Backend Automation (n8n)
│
├── Document Verification
│
├── Deadline Alert Workflow
│       └── Twilio SMS
│
└── Escalation Workflow
└── Vapi Voice Agent + Twilio Call

```

---

## Technologies Used

### Mobile Application
- Flutter
- Google ML Kit OCR

### Backend Automation
- n8n Workflow Engine
- Webhook-based backend architecture

### AI and Communication
- Mistral LLM (via OpenRouter)
- Twilio SMS API
- Vapi Voice Assistant

---

## Configuration

Sensitive configuration values are stored in an `.env` file and are **not included in this repository**.

Example `.env.example`:

```

API_BASE_URL=
VERIFY_ENDPOINT=
SMS_ENDPOINT=
ESCALATE_ENDPOINT=
MY_PHONE=
```

Create your own `.env` file with the required values before running the application. Here for prototyping purpose, `MY_PHONE` was used as a same phone number where sms and AI Agent Escalation Service Call was received.
You can create separate variables to store different numbers. 

---

## Project Structure

```

lib
├── screens
│     UI components for document upload, scheme tracking and application status
│
├── services
│     API communication with backend workflows (n8n)
│
└── main.dart
Application entry point

```

---

## Hackathon Context

This project was developed during the **Loop Hackathon 2026**, where our team built **KrushiMitra**, an AI-powered platform designed to help farmers discover and apply for government schemes more easily.

Out of **500+ participating teams**, only **30 teams reached the finals**, and our team secured **1st place**.

---

## Team Project

Main project repository:  
https://github.com/loop-hackathon/krushi-mitra

---
## Screenshots

| OCR Upload and Verification | Saved Scheme Page and SMS Alert | Application Status and Escalation Service |
|-------------|-------------|-------------|
| ![Upload_Document_Page](./screenshots/upload_doc_page_ss.jpeg)  | ![Saved_scheme_Page](./screenshots/saved_scheme_page_ss.jpeg) | ![application_status_page](./screenshots/application_status_page_ss.jpeg) |
| ![Upload_landrecord](./screenshots/upload_doc_landrec_ss.jpeg)  | ![deadline_sms_received_ss](./screenshots/deadline_sms_received_ss.jpeg) | ![escalation_call_ss](./screenshots/escalation_call_ss.jpeg) |

---
## License

This repository is provided for educational and demonstration purposes.

---

## Author

Shantanu Nagwekar

---


