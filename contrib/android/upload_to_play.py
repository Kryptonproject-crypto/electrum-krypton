#!/usr/bin/env python3
"""Upload an Android App Bundle to Google Play (Android Publisher API v3).

The release is created as a *draft* on the chosen track: review and roll it
out from the Play Console. The app must already exist in the Play Console,
and its first bundle must have been uploaded by hand.

Credentials: a Google Cloud service account JSON key, in the environment
variable PLAY_SERVICE_ACCOUNT_JSON, invited in the Play Console
(Users and permissions) with the "Release apps to testing tracks" and/or
"Release to production" permissions.

Release notes: <release-notes-dir>/<lang>/changelogs/<versionCode>.txt, or
<release-notes-dir>/<lang>/changelogs/default.txt (fastlane layout).
"""

import argparse
import glob
import json
import os
import sys

import requests
from google.auth.transport.requests import AuthorizedSession
from google.oauth2 import service_account

API = 'https://androidpublisher.googleapis.com/androidpublisher/v3/applications'
UPLOAD_API = 'https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications'
SCOPE = 'https://www.googleapis.com/auth/androidpublisher'
MAX_NOTES = 500  # Play limit per language


def check(resp: requests.Response, what: str) -> dict:
    if not resp.ok:
        sys.exit(f'Google Play API error during {what}: HTTP {resp.status_code}\n{resp.text}')
    return resp.json() if resp.content else {}


def release_notes(notes_dir: str, version_code: int) -> list:
    notes = []
    if not notes_dir or not os.path.isdir(notes_dir):
        return notes
    for lang in sorted(os.listdir(notes_dir)):
        base = os.path.join(notes_dir, lang, 'changelogs')
        for name in (f'{version_code}.txt', 'default.txt'):
            path = os.path.join(base, name)
            if os.path.isfile(path):
                with open(path, encoding='utf-8') as f:
                    text = f.read().strip()
                if text:
                    notes.append({'language': lang, 'text': text[:MAX_NOTES]})
                break
    return notes


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--package', required=True)
    ap.add_argument('--track', required=True, choices=['internal', 'alpha', 'beta', 'production'])
    ap.add_argument('--aab', required=True, nargs='+', help='path of the .aab (a glob is accepted)')
    ap.add_argument('--release-notes-dir', default='')
    args = ap.parse_args()

    aabs = [p for pattern in args.aab for p in glob.glob(pattern)]
    if len(aabs) != 1:
        sys.exit(f'expected exactly one .aab, found: {aabs}')
    aab = aabs[0]

    key = os.environ.get('PLAY_SERVICE_ACCOUNT_JSON', '')
    if not key:
        sys.exit('PLAY_SERVICE_ACCOUNT_JSON is not set')
    creds = service_account.Credentials.from_service_account_info(json.loads(key), scopes=[SCOPE])
    session = AuthorizedSession(creds)
    app = f'{API}/{args.package}'

    edit_id = check(session.post(f'{app}/edits', json={}), 'edit creation')['id']
    print(f'edit {edit_id} created')

    with open(aab, 'rb') as f:
        resp = session.post(
            f'{UPLOAD_API}/{args.package}/edits/{edit_id}/bundles',
            params={'uploadType': 'media'},
            headers={'Content-Type': 'application/octet-stream'},
            data=f,
            timeout=900,
        )
    version_code = check(resp, 'bundle upload')['versionCode']
    print(f'uploaded {os.path.basename(aab)} as versionCode {version_code}')

    release = {'versionCodes': [str(version_code)], 'status': 'draft'}
    notes = release_notes(args.release_notes_dir, version_code)
    if notes:
        release['releaseNotes'] = notes
    check(session.put(f'{app}/edits/{edit_id}/tracks/{args.track}',
                      json={'track': args.track, 'releases': [release]}), 'track update')
    check(session.post(f'{app}/edits/{edit_id}:commit'), 'commit')
    print(f'draft release with versionCode {version_code} created on track "{args.track}"')


if __name__ == '__main__':
    main()
