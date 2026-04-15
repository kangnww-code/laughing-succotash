"""
Retrieve Anthropic organization API key details via the Admin API.

Usage:
    export API_KEY_ID=<your-api-key-id>
    export ANTHROPIC_ADMIN_API_KEY=<your-admin-api-key>
    python api_key_retrieval.py
"""

import os
import sys
import json
import urllib.request
import urllib.error


ANTHROPIC_API_BASE = "https://api.anthropic.com"
ANTHROPIC_VERSION = "2023-06-01"


def get_api_key(api_key_id: str, admin_api_key: str) -> dict:
    """Retrieve details for a specific API key by ID."""
    url = f"{ANTHROPIC_API_BASE}/v1/organizations/api_keys/{api_key_id}"
    req = urllib.request.Request(
        url,
        headers={
            "anthropic-version": ANTHROPIC_VERSION,
            "x-api-key": admin_api_key,
        },
    )
    try:
        with urllib.request.urlopen(req) as response:
            return json.loads(response.read().decode())
    except urllib.error.HTTPError as e:
        body = e.read().decode()
        raise RuntimeError(
            f"HTTP {e.code} from Anthropic API: {body}"
        ) from e


def main() -> None:
    api_key_id = os.environ.get("API_KEY_ID")
    admin_api_key = os.environ.get("ANTHROPIC_ADMIN_API_KEY")

    if not api_key_id:
        print("Error: API_KEY_ID environment variable is not set.", file=sys.stderr)
        sys.exit(1)
    if not admin_api_key:
        print(
            "Error: ANTHROPIC_ADMIN_API_KEY environment variable is not set.",
            file=sys.stderr,
        )
        sys.exit(1)

    result = get_api_key(api_key_id, admin_api_key)
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
