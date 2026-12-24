#!/bin/sh

set -eu

# Telegram Bot API endpoint
TELEGRAM_API="https://api.telegram.org/bot${INPUT_TOKEN}"

# Default values
PARSE_MODE="${INPUT_FORMAT:-}"
DISABLE_WEB_PAGE_PREVIEW="${INPUT_DISABLE_WEB_PAGE_PREVIEW:-false}"
DISABLE_NOTIFICATION="${INPUT_DISABLE_NOTIFICATION:-false}"

# Build message content
if [ -n "${INPUT_MESSAGE_FILE:-}" ] && [ -f "${INPUT_MESSAGE_FILE}" ]; then
  MESSAGE=$(cat "${INPUT_MESSAGE_FILE}")
elif [ -n "${INPUT_MESSAGE:-}" ]; then
  MESSAGE="${INPUT_MESSAGE}"
else
  # Default message for GitHub Actions
  MESSAGE="🔔 *GitHub Actions*

📦 Repository: \`${GITHUB_REPOSITORY:-unknown}\`
🔀 Event: \`${GITHUB_EVENT_NAME:-unknown}\`
👤 Actor: \`${GITHUB_ACTOR:-unknown}\`
🔗 [View Workflow](${GITHUB_SERVER_URL:-https://github.com}/${GITHUB_REPOSITORY:-}/actions/runs/${GITHUB_RUN_ID:-})"
fi

# Function to send text message
send_message() {
  local chat_id="$1"
  local message="$2"
  local thread_id="${3:-}"
  
  # Build JSON payload
  JSON_PAYLOAD=$(cat <<EOF
{
  "chat_id": "${chat_id}",
  "text": $(echo "$message" | jq -Rs .),
  "disable_web_page_preview": ${DISABLE_WEB_PAGE_PREVIEW},
  "disable_notification": ${DISABLE_NOTIFICATION}
EOF
)

  # Add parse_mode if set
  if [ -n "${PARSE_MODE}" ]; then
    JSON_PAYLOAD="${JSON_PAYLOAD}, \"parse_mode\": \"${PARSE_MODE}\""
  fi

  # Add message_thread_id if set (for topic support)
  if [ -n "${thread_id}" ]; then
    JSON_PAYLOAD="${JSON_PAYLOAD}, \"message_thread_id\": ${thread_id}"
  fi

  JSON_PAYLOAD="${JSON_PAYLOAD}}"

  # Send request
  RESPONSE=$(curl -s -X POST "${TELEGRAM_API}/sendMessage" \
    -H "Content-Type: application/json" \
    -d "${JSON_PAYLOAD}")

  # Check response
  OK=$(echo "$RESPONSE" | jq -r '.ok')
  if [ "$OK" != "true" ]; then
    ERROR_DESC=$(echo "$RESPONSE" | jq -r '.description // "Unknown error"')
    echo "Error sending message: ${ERROR_DESC}"
    exit 1
  fi

  echo "Message sent successfully!"
}

# Prepare a file path for use in curl -F "field=@path"
form_path() {
  local path="$1"

  # Backward compatibility: earlier versions expanded $GITHUB_WORKSPACE in paths
  case "$path" in
    '$GITHUB_WORKSPACE/'*) path="${GITHUB_WORKSPACE:-.}/${path#*/}" ;;
    '${GITHUB_WORKSPACE}/'*) path="${GITHUB_WORKSPACE:-.}/${path#*/}" ;;
  esac

  # Quote the path so curl does not treat ";" or "," as separators
  printf '"%s"' "$(printf '%s' "$path" | sed 's/[\\"]/\\&/g')"
}

# Function to send photo
send_photo() {
  local chat_id="$1"
  local photo="$2"
  local caption="${3:-}"
  local thread_id="${4:-}"

  # Build curl arguments as a quoted list; values are never evaluated by the shell
  set -- --form-string "chat_id=${chat_id}" -F "photo=@$(form_path "${photo}")"

  if [ -n "${caption}" ]; then
    set -- "$@" --form-string "caption=${caption}"
  fi

  if [ -n "${PARSE_MODE}" ]; then
    set -- "$@" --form-string "parse_mode=${PARSE_MODE}"
  fi

  if [ -n "${thread_id}" ]; then
    set -- "$@" --form-string "message_thread_id=${thread_id}"
  fi

  RESPONSE=$(curl -s -X POST "${TELEGRAM_API}/sendPhoto" "$@")

  OK=$(echo "$RESPONSE" | jq -r '.ok')
  if [ "$OK" != "true" ]; then
    ERROR_DESC=$(echo "$RESPONSE" | jq -r '.description // "Unknown error"')
    echo "Error sending photo: ${ERROR_DESC}"
    exit 1
  fi

  echo "Photo sent successfully!"
}

# Function to send document
send_document() {
  local chat_id="$1"
  local document="$2"
  local caption="${3:-}"
  local thread_id="${4:-}"

  # Build curl arguments as a quoted list; values are never evaluated by the shell
  set -- --form-string "chat_id=${chat_id}" -F "document=@$(form_path "${document}")"

  if [ -n "${caption}" ]; then
    set -- "$@" --form-string "caption=${caption}"
  fi

  if [ -n "${PARSE_MODE}" ]; then
    set -- "$@" --form-string "parse_mode=${PARSE_MODE}"
  fi

  if [ -n "${thread_id}" ]; then
    set -- "$@" --form-string "message_thread_id=${thread_id}"
  fi

  RESPONSE=$(curl -s -X POST "${TELEGRAM_API}/sendDocument" "$@")

  OK=$(echo "$RESPONSE" | jq -r '.ok')
  if [ "$OK" != "true" ]; then
    ERROR_DESC=$(echo "$RESPONSE" | jq -r '.description // "Unknown error"')
    echo "Error sending document: ${ERROR_DESC}"
    exit 1
  fi

  echo "Document sent successfully!"
}

# Main execution
echo "🚀 Telegram GitHub Action"
echo "========================="

# Validate required inputs
if [ -z "${INPUT_TOKEN:-}" ]; then
  echo "Error: Telegram bot token is required"
  exit 1
fi

if [ -z "${INPUT_TO:-}" ]; then
  echo "Error: Telegram chat ID is required"
  exit 1
fi

THREAD_ID="${INPUT_MESSAGE_THREAD_ID:-}"

# Send text message
if [ -n "${MESSAGE}" ]; then
  echo "📤 Sending message to chat: ${INPUT_TO}"
  if [ -n "${THREAD_ID}" ]; then
    echo "📌 Topic/Thread ID: ${THREAD_ID}"
  fi
  send_message "${INPUT_TO}" "${MESSAGE}" "${THREAD_ID}"
fi

# Send photo if provided
if [ -n "${INPUT_PHOTO:-}" ]; then
  echo "📷 Sending photo: ${INPUT_PHOTO}"
  send_photo "${INPUT_TO}" "${INPUT_PHOTO}" "${MESSAGE}" "${THREAD_ID}"
fi

# Send document if provided
if [ -n "${INPUT_DOCUMENT:-}" ]; then
  echo "📄 Sending document: ${INPUT_DOCUMENT}"
  send_document "${INPUT_TO}" "${INPUT_DOCUMENT}" "" "${THREAD_ID}"
fi

echo "✅ Done!"
