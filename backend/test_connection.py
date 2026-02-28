import requests
import time

# Wait a moment for the server to be fully ready
time.sleep(2)

try:
    response = requests.get("http://127.0.0.1:8000/health")
    print(f"Health check response: {response.status_code}")
    print(f"Response body: {response.text}")
except requests.exceptions.ConnectionError as e:
    print(f"Connection error: {e}")

try:
    response = requests.get("http://127.0.0.1:8000/api/ping")
    print(f"Ping response: {response.status_code}")
    print(f"Response body: {response.text}")
except requests.exceptions.ConnectionError as e:
    print(f"Connection error on ping: {e}")