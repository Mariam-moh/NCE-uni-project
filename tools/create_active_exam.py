#!/usr/bin/env python3
"""Create an ACTIVE exam on NCE backend (same flow as Postman collection)."""

import json
import sys
import urllib.error
import urllib.request
from datetime import datetime, timedelta, timezone

BASE = "https://nce-backend.aa-labs.tech"
COURSE_ID = 8


def api(method, path, body=None, token=None):
    url = f"{BASE}{path}"
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            return json.loads(resp.read().decode())
    except urllib.error.HTTPError as e:
        err = e.read().decode()
        print(f"HTTP {e.code} {path}: {err}", file=sys.stderr)
        raise


def main():
    print("1. Login Dean...")
    login = api("POST", "/auth/login", {
        "nationalId": "50101010101",
        "password": "dean123",
        "role": "Dean",
    })
    token = login["data"]["token"]
    print(f"   OK: {login['data']['user']['name']}")

    now = datetime.now(timezone.utc)
    start = (now - timedelta(minutes=5)).strftime("%Y-%m-%dT%H:%M:%S.000Z")
    end = (now + timedelta(hours=2)).strftime("%Y-%m-%dT%H:%M:%S.000Z")

    print(f"2. Create exam ({start} -> {end})...")
    exam = api("POST", "/exam/create", {
        "title": "Live Test Exam",
        "duration": 60,
        "type": "MIDTERM",
        "courseId": COURSE_ID,
        "scheduledStart": start,
        "scheduledEnd": end,
    }, token=token)
    exam_id = exam["data"]["id"]
    status = exam["data"].get("scheduleStatus", "?")
    print(f"   OK: exam id={exam_id}, scheduleStatus={status}")

    questions = [
        ("What does CPU stand for?", "Central Processing Unit"),
        ("What does RAM stand for?", "Random Access Memory"),
        ("What is 2 + 2?", "4"),
    ]
    print("3. Add questions...")
    for text, answer in questions:
        api("POST", f"/exam/{exam_id}/question", {
            "text": text,
            "correctAnswer": answer,
        }, token=token)
        print(f"   + {text}")

    print("4. Verify student view...")
    student_login = api("POST", "/auth/login", {
        "nationalId": "30101010101",
        "password": "student123",
        "role": "Student",
    })
    student_token = student_login["data"]["token"]
    exams = api("GET", "/exam/all", token=student_token)
    new_exam = next((e for e in exams["data"] if e["id"] == exam_id), None)
    if new_exam:
        print(f"   Student sees: id={new_exam['id']} title={new_exam['title']} status={new_exam['scheduleStatus']}")
    else:
        print("   WARNING: exam not visible to student", file=sys.stderr)

    print(f"\nDone. Hot-restart app and login as Student 30101010101 / student123")
    print(f"New exam id: {exam_id}")


if __name__ == "__main__":
    main()
