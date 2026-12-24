# Telegram Topic Notify

A GitHub Action that sends Telegram messages, photos and documents to a chat, group or channel. It can post to a specific topic in a forum supergroup through `message_thread_id`.

## Usage

```yml
name: Telegram Notification
on: [push]

jobs:
  notify:
    runs-on: ubuntu-latest
    steps:
      - uses: Salmansha08/telegram-github-action@master
        with:
          to: ${{ secrets.TELEGRAM_CHAT_ID }}
          token: ${{ secrets.TELEGRAM_BOT_TOKEN }}
          message: |
            New push to ${{ github.repository }}

            Commit: ${{ github.event.head_commit.message }}
            Author: ${{ github.actor }}
```

If you set neither `message` nor `message_file`, the action sends a short summary with the repository, event, actor and a link to the workflow run.

### Send to a topic

```yml
- uses: Salmansha08/telegram-github-action@master
  with:
    to: ${{ secrets.TELEGRAM_CHAT_ID }}
    token: ${{ secrets.TELEGRAM_BOT_TOKEN }}
    message_thread_id: ${{ secrets.TELEGRAM_THREAD_ID }}
    message: "Build #${{ github.run_number }} passed"
```

### Send a photo or document

The file must exist in the workspace, so run `actions/checkout` or the step that creates it first.

```yml
- uses: Salmansha08/telegram-github-action@master
  with:
    to: ${{ secrets.TELEGRAM_CHAT_ID }}
    token: ${{ secrets.TELEGRAM_BOT_TOKEN }}
    message: "Build screenshot"
    photo: "./screenshot.png"
    document: "./build-report.pdf"
```

The text is always sent as its own message first. A photo also carries it as a caption, which Telegram limits to 1024 characters. Documents are sent without a caption.

## Inputs

| Input                      | Required | Description                                                      |
| -------------------------- | -------- | ---------------------------------------------------------------- |
| `to`                       | Yes      | Chat ID of the user, group or channel                            |
| `token`                    | Yes      | Bot API token                                                    |
| `message`                  | No       | Text to send                                                     |
| `message_file`             | No       | Path to a file with the text. Overrides `message`                |
| `message_thread_id`        | No       | Topic ID in a forum supergroup                                   |
| `photo`                    | No       | Path to a photo                                                  |
| `document`                 | No       | Path to a document                                               |
| `format`                   | No       | `markdown` or `html`. Plain text if not set                      |
| `disable_web_page_preview` | No       | Turn off link previews. Default `false`                          |
| `disable_notification`     | No       | Send the text message silently. Default `false`                  |

The action does not escape your text. With `format` set, Telegram rejects messages containing invalid markup, for example a commit message with a stray `<` in `html` mode. Leave `format` unset if you don't control the content.

## Setup

1. **Bot token:** send `/newbot` to [@BotFather](https://t.me/BotFather) and copy the token. Add the bot to your group or channel.
2. **Chat ID:** send a message in the chat, then open `https://api.telegram.org/bot<TOKEN>/getUpdates` and look for `"chat": {"id": ...}`. Group IDs are negative.
3. **Topic ID (optional):** copy the link of a message in the topic. In `https://t.me/c/<chat>/<topic>/<message>`, the middle number is the topic ID.
4. **Secrets:** in your repository, go to **Settings > Secrets and variables > Actions** and add `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID` and, if you use topics, `TELEGRAM_THREAD_ID`.

If you store the secrets in a GitHub environment instead, name that environment in the job:

```yml
jobs:
  notify:
    runs-on: ubuntu-latest
    environment: "Telegram Github Action"
```

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

## License

[MIT](LICENSE). Based on [appleboy/telegram-action](https://github.com/appleboy/telegram-action).
