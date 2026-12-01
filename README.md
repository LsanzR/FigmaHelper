<p align="center">
  <img src="Assets/AppIcon.png" width="128" alt="Figma Helper icon">
</p>

<h1 align="center">Figma Helper</h1>

<p align="center">
  A small native macOS app that downloads the JSON of any Figma frame or section, and keeps you within your Figma API rate limit.
</p>

---

## What it does

Figma's REST API can return the full structure of a node (layers, positions, styles) as JSON. Doing that by hand means copying file keys and node ids into a `curl` command:

```sh
curl -s -H "X-Figma-Token: $FIGMA_TOKEN" \
  "https://api.figma.com/v1/files/<FILE_KEY>/nodes?ids=<NODE_ID>" -o node.json
```

Figma Helper does the same from a window:

- **Paste a Figma link** and it extracts the file key and node id for you.
- **Pick a folder and a file name**, then download the JSON (optionally pretty-printed).
- **Track your rate limit.** Choose your plan and seat type to see how many requests you have left, when the next one frees up, and how long a batch of requests would take.
- **Look back** at recent requests, re-use their links or reveal the saved files in Finder.
- **Keep your token safe** in the macOS Keychain.

## Requirements

- macOS 14 Sonoma or later
- Xcode 27 or later, to build from source (the project uses Swift 6.2 and SwiftUI APIs from the 27 SDK)
- A Figma account and a personal access token

## Installation

There are no prebuilt releases yet, so build it from source:

```sh
git clone https://github.com/<your-user>/FigmaHelper.git
cd FigmaHelper
./build-app.sh
open build/FigmaHelper.app
```

`build-app.sh` builds a release binary and wraps it in `build/FigmaHelper.app`. You can drag the app to `/Applications`.

> **Code signing.** The script signs the app with the first *Apple Development* certificate in your Keychain, or uses `SIGN_IDENTITY` if you set it. Without a certificate it falls back to ad-hoc signing. The app still works, but macOS will ask for your password to read the token again after every rebuild.

## Getting a Figma token

1. In Figma, open **Settings → Security → Personal access tokens** and generate a new token.
2. Give it a name and an expiration date.
3. Enable these scopes:
   - `file_content:read`: **required**. Lets the app read node structure, positions and styles.
   - `file_metadata:read`: optional. File name, last modified date.
   - `library_content:read`: optional. Published components and styles.
4. Copy the token straight away, because Figma only shows it once.

## Usage

1. Open **Figma Helper → Settings… (⌘,)**, paste your token and click **Save to Keychain**.
2. In Figma, right click a frame or section and choose **Copy link to selection**.
3. Paste the link into the app. It shows the file key and node id it found.
4. Choose a destination folder. The file name is suggested from the link; type your own to override it.
5. Click **Download JSON** (⌘↩). When it finishes, use the folder button to show the file in Finder.

### Rate-limit budget

The nodes endpoint is a Tier 1 Figma API endpoint. Its limit depends on your plan and seat:

| Seat         | Starter  | Professional | Organization | Enterprise |
|--------------|----------|--------------|--------------|------------|
| View, Collab | 20/month | 20/month     | 20/month     | 20/month   |
| Dev, Full    | n/a*     | 10/min       | 15/min       | 20/min     |

\* Starter plans have no Dev/Full seats, so the View/Collab limit applies.

Select your plan and seat in the **Rate-Limit Budget** section. The app counts the requests it sends and warns you before you go over. If Figma answers with a rate-limit error, the app shows how long to wait.

The counter only includes requests made with this app. Calls you make elsewhere with the same token also count towards Figma's limit.

## Privacy

- Your token is stored only in your macOS Keychain.
- Request history is stored locally in `~/Library/Application Support/FigmaHelper/`. Entries older than 90 days are deleted automatically.
- The app talks only to `api.figma.com`. There is no analytics or telemetry.

## Development

```sh
swift run     # run without building the .app bundle
swift test    # run the test suite
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for how the project is organised. To change the app icon, edit and run `python3 Assets/make-icon.py` (requires [Pillow](https://pypi.org/project/pillow/)).

## License

Released under the [MIT License](LICENSE).

---

Figma Helper is an independent project and is not affiliated with, endorsed by, or sponsored by Figma, Inc. "Figma" is a trademark of Figma, Inc.
