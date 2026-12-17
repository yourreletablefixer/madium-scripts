import os
import time
import logging
from DrissionPage import ChromiumPage, ChromiumOptions

# --- CONFIGURATION ---
CHECK_INTERVAL_SECONDS = 30
MIN_DISCOUNT_PERCENT = 10.0
TARGET_ITEM_NAME = ""


def find_browser_path():
    """Return the first installed Chrome/Edge executable, or None if none is present."""
    candidates = [
        os.path.expandvars(r"%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe"),
        os.path.expandvars(r"%PROGRAMFILES%\Google\Chrome\Application\chrome.exe"),
        os.path.expandvars(r"%PROGRAMFILES(X86)%\Google\Chrome\Application\chrome.exe"),
        os.path.expandvars(r"%LOCALAPPDATA%\Microsoft\Edge\Application\msedge.exe"),
        os.path.expandvars(r"%PROGRAMFILES%\Microsoft\Edge\Application\msedge.exe"),
        os.path.expandvars(r"%PROGRAMFILES(X86)%\Microsoft\Edge\Application\msedge.exe"),
    ]
    for candidate in candidates:
        if candidate and os.path.exists(candidate):
            return candidate
    return None


def build_browser_options():
    browser_path = find_browser_path()
    if not browser_path:
        raise FileNotFoundError(
            "No Chrome/Edge browser was found on this machine. Install Chrome or Edge, "
            "then rerun the script."
        )

    options = ChromiumOptions()
    options.set_browser_path(browser_path)
    options.headless(False)
    return options

# Optional Telegram Notifications
TELEGRAM_BOT_TOKEN = "8718401935:AAEslLszWUdcmmXT4TG8zgEp5RWZJWkfOTA"
TELEGRAM_CHAT_ID = "5864246663"  # Put your numeric personal chat ID here

logging.basicConfig(level=logging.INFO, format="%(asctime)s - %(levelname)s - %(message)s")


def send_telegram_alert(page: ChromiumPage, message: str):
    """Sends a Telegram alert using a secondary request inside the browser session."""
    if not TELEGRAM_BOT_TOKEN or not TELEGRAM_CHAT_ID:
        return
    url = f"https://api.telegram.org/bot{TELEGRAM_BOT_TOKEN}/sendMessage"
    payload = {"chat_id": TELEGRAM_CHAT_ID, "text": message, "parse_mode": "Markdown"}
    try:
        page.session.post(url, json=payload)
    except Exception as e:
        logging.error(f"Telegram alert error: {e}")


def main():
    seen_ids = set()
    page = None

    try:
        page = ChromiumPage(addr_or_opts=build_browser_options())
    except FileNotFoundError as exc:
        logging.error("%s", exc)
        raise SystemExit(1)

    logging.info("Starting CS.Money browser monitoring session...")

    try:
        while True:
            # Load the live JSON API endpoint directly through the browser context
            target_api = "https://trade.cs.money/2.0/load_bots_inventory?limit=60&offset=0&order=desc&sort=discount&withStack=true"
            page.get(target_api)

            # Check if Cloudflare challenge page intercepted the load
            if "Just a moment" in page.html or "cf-browser-verification" in page.html:
                logging.warning("Cloudflare challenge active. Waiting for automatic resolution...")
                time.sleep(10)
                continue

            try:
                data = page.json
            except Exception:
                logging.error("Failed to parse page body as JSON. Retrying...")
                time.sleep(CHECK_INTERVAL_SECONDS)
                continue

            items = data.get("items", [])
            if not items:
                logging.info("Connected successfully, but 0 items returned.")
                time.sleep(CHECK_INTERVAL_SECONDS)
                continue

            for item in items:
                item_id = item.get("id")
                if not item_id or item_id in seen_ids:
                    continue
                seen_ids.add(item_id)

                name = item.get("fullName") or item.get("name", "Unknown Item")
                price = item.get("price", 0.0)
                discount = abs(item.get("discount", 0.0))
                float_val = item.get("float") or item.get("wear") or "N/A"
                inspect_url = f"https://cs.money/market/buy/?search={name.replace(' ', '%20')}"

                if TARGET_ITEM_NAME and TARGET_ITEM_NAME.lower() not in name.lower():
                    continue

                if discount >= MIN_DISCOUNT_PERCENT:
                    logging.info(f"MATCH: {name} | Price: ${price} | Discount: {discount}%")

                    alert_msg = (
                        f"🔥 **CS.Money Deal Alert!**\n\n"
                        f"**Item:** `{name}`\n"
                        f"**Price:** `${price}`\n"
                        f"**Discount:** `{discount}%`\n"
                        f"**Float:** `{float_val}`\n\n"
                        f"[View Listing]({inspect_url})"
                    )
                    send_telegram_alert(page, alert_msg)

            time.sleep(CHECK_INTERVAL_SECONDS)

    except KeyboardInterrupt:
        logging.info("Monitor stopped by user.")
    finally:
        if page is not None:
            page.quit()


if __name__ == "__main__":
    main()