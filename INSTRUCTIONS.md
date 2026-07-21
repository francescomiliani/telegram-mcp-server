# Istruzioni — Telegram MCP Server

## Setup rapido

### 1. Clona e installa

```bash
git clone <repo>
cd telegram-mcp-server
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

### 2. Genera la session string

```bash
python session_string_generator.py --qr
```

Scansiona il QR code con Telegram → ottieni una stringa da usare come `TELEGRAM_SESSION_STRING`.

### 3. Configura

Copia `.env.example` in `.env`:

```env
TELEGRAM_API_ID=12345
TELEGRAM_API_HASH=abcdef1234567890
TELEGRAM_SESSION_STRING=1AA... (stringa generata sopra)
```

Opzionali:

```env
# Solo strumenti di lettura
TELEGRAM_EXPOSED_TOOLS=read-only

# Multi-account
TELEGRAM_SESSION_STRING_LAVORO=...
TELEGRAM_SESSION_STRING_PERSONALE=...

# Proxy
TELEGRAM_PROXY_TYPE=socks5
TELEGRAM_PROXY_HOST=127.0.0.1
TELEGRAM_PROXY_PORT=1080
```

### 4. Avvia

```bash
# stdio (default)
python main.py

# streamable HTTP
MCP_TRANSPORT=http python main.py
```

HTTP ascolta su `127.0.0.1:8765` (endpoint `/mcp`).

---

## Collegamento da client AI

### Claude Code
```bash
claude mcp add --transport http telegram http://127.0.0.1:8765/mcp
```

### Codex
```bash
codex mcp add telegram --url http://127.0.0.1:8765/mcp
```

### Claude Desktop (via mcp-remote)
```json
{
  "mcpServers": {
    "telegram": {
      "command": "npx",
      "args": ["-y", "mcp-remote", "http://127.0.0.1:8765/mcp"]
    }
  }
}
```

---

## Riferimento completo strumenti

### Chat

| Strumento | Quando chiamarlo | Output |
|---|---|---|
| `list_chats(page, page_size)` | All'avvio, per scoprire quali chat sono disponibili e ottenere i loro ID | JSON array: `[{chat_id, title}]` |
| `list_chats(chat_type, limit, unread_only, unmuted_only, archived, with_about)` | Quando serve una lista con filtri (solo utenti, solo gruppi, solo non letti, ecc.) | JSON array: `[{chat_id, title, name, type, username, unread, muted, archived, about}]` |
| `get_chat(chat_id)` | Per ottenere info dettagliate su una chat specifica | JSON con metadata: `{id, title, type, username, participants, unread, archived, last_message}` |
| `search_public_chats(query, limit)` | Per cercare canali/gruppi/bot pubblici per nome | JSON array: `[{id, name, type, username}]` |
| `resolve_username(username)` | Per convertire un @username in ID numerico | Risposta cruda di Telethon con l'entità risolta |
| `get_full_chat(chat_id)` | Per leggere la descrizione/about di un canale/gruppo | JSON: `{id, title, username, about, participants_count, linked_chat_id}` |
| `get_common_chats(user_id, limit)` | Per scoprire quali gruppi hai in comune con un utente | Testo con `Chat ID, Title, Type, Username` per ogni chat comune |
| `subscribe_public_channel(channel)` | Per iscriversi a un canale pubblico | Testo: `"Subscribed to {title}."` |
| `mute_chat(chat_id)` | Per silenziare le notifiche di una chat | Testo: `"Chat {id} muted."` |
| `unmute_chat(chat_id)` | Per riattivare le notifiche di una chat | Testo: `"Chat {id} unmuted."` |
| `archive_chat(chat_id)` | Per archiviare una chat | Testo: `"Chat {id} archived."` |
| `unarchive_chat(chat_id)` | Per rimuovere una chat dall'archivio | Testo: `"Chat {id} unarchived."` |
| `get_message_read_by(chat_id, message_id)` | Per vedere chi ha letto un messaggio (gruppi piccoli, messaggi recenti) | JSON: `{chat_id, message_id, read_by: [{user_id, read_at}], count}` |
| `get_message_link(chat_id, message_id, thread)` | Per ottenere il link t.me/... a un messaggio specifico | Testo: `"Link: https://t.me/..."` |
| `list_topics(chat_id, limit, search_query)` | Per elencare i topic di un supergruppo con forum | JSON array: `[{id, title, total_messages, unread, closed, hidden, last_activity}]` |
| `enable_forum_topics(chat_id)` | Per attivare i forum topic in un supergruppo | Testo: `"Forum topics enabled for {title}."` |
| `create_forum_topic(chat_id, title)` | Per creare un nuovo topic in un supergruppo forum | JSON: `[{chat_id, topic_id, title}]` |

### Messaggi

| Strumento | Quando chiamarlo | Output |
|---|---|---|
| `get_messages(chat_id, page, page_size)` | Per leggere i messaggi di una chat uno alla volta (pagination) | Testo: `"ID: {id} | Nome (@user) [id=N] | Date: ... | Message: {text}"` |
| `list_messages(chat_id, limit, search_query, from_date, to_date)` | Per cercare messaggi con filtri data/testo | JSON array: `[{id, sender, date, text, grouped_id, reply_to, reply_quote, engagement}]` |
| `get_history(chat_id, limit)` | Per ottenere la cronologia completa di una chat | JSON array con `message_to_dict` ricco: `{id, sender, date, text, media, reply_to, forwarded, edited, pinned, engagement, comments, buttons, urls}` |
| `get_message_context(chat_id, message_id, context_size)` | Per capire il contesto intorno a un messaggio (cosa c'è prima e dopo) | JSON array: `[{id, sender, date, is_target, text, reply_to, replied_message}]` |
| `search_messages(chat_id, query, limit)` | Per cercare testualmente in una chat specifica | JSON array: `[{id, sender, date, text, reply_to}]` |
| `search_global(query, page, page_size)` | Per cercare in **tutte** le chat pubbliche e canali | JSON array: `[{chat_name, chat_id, id, sender, date, text}]` |
| `get_pinned_messages(chat_id)` | Per vedere i messaggi fissati in una chat | JSON array: `[{id, sender, date, text, reply_to}]` |
| `send_message(chat_id, message, parse_mode)` | Per inviare un messaggio di testo | Testo: `"Message sent successfully."` |
| `reply_to_message(chat_id, message_id, text, parse_mode)` | Per rispondere a un messaggio specifico | Testo: `"Replied to message {id} in chat {id}."` |
| `forward_message(from_chat_id, message_id, to_chat_id, expand_album)` | Per inoltrare un messaggio (auto-espande album se singolo ID) | Testo: `"Message {id} forwarded from {from} to {to}."` |
| `forward_messages(from_chat_id, message_ids, to_chat_id)` | Per inoltrare più messaggi in un'unica chiamata atomica | Testo: `"{N} messages forwarded from {from} to {to}."` |
| `edit_message(chat_id, message_id, new_text)` | Per modificare un messaggio già inviato | Testo: `"Message {id} edited."` |
| `delete_message(chat_id, message_id)` | Per cancellare un messaggio | Testo: `"Message {id} deleted."` |
| `delete_messages_bulk(chat_id, message_ids, revoke)` | Per cancellare più messaggi in una volta | Testo: `"Deleted {N} of {M} messages from chat {id}."` |
| `delete_chat_history(chat_id, max_id, revoke)` | Per cancellare l'intera cronologia di una chat | Testo: `"Chat {id} history cleared for both parties/for you: {N} messages deleted."` |
| `pin_message(chat_id, message_id)` | Per fissare un messaggio in chat | Testo: `"Message {id} pinned in chat {id}."` |
| `unpin_message(chat_id, message_id)` | Per rimuovere un messaggio fissato | Testo: `"Message {id} unpinned in chat {id}."` |
| `unpin_all_messages(chat_id)` | Per rimuovere tutti i messaggi fissati | Testo: `"All messages unpinned in chat {id}."` |
| `mark_as_read(chat_id)` | Per segnare tutti i messaggi come letti | Testo: `"Marked all messages as read in chat {id}."` |
| `send_scheduled_message(chat_id, message, schedule_date)` | Per programmare un messaggio nel futuro | Testo: `"Scheduled message {id} for {ISO-date} in chat {id}."` |
| `get_scheduled_messages(chat_id)` | Per vedere i messaggi programmati in una chat | Testo con elenco: `"ID: {id} | Scheduled: {date} | Text: {preview}"` |
| `delete_scheduled_message(chat_id, message_ids)` | Per cancellare messaggi programmati | Testo: `"Deleted {N} scheduled message(s) from chat {id}."` |
| `send_reaction(chat_id, message_id, emoji, big)` | Per reagire a un messaggio con un'emoji | Testo: `"Reaction '{emoji}' sent to message {id} in chat {id}."` |
| `remove_reaction(chat_id, message_id)` | Per rimuovere la propria reazione | Testo: `"Reaction removed from message {id} in chat {id}."` |
| `get_message_reactions(chat_id, message_id, limit)` | Per vedere chi ha reagito a un messaggio | JSON: `{message_id, chat_id, reactions: [{user_id, emoji, date}], count}` |
| `list_inline_buttons(chat_id, message_id, limit)` | Per ispezionare i bottoni inline su un messaggio | JSON: `[{index, text, has_callback, url}]` con metadata `{message_id, date}` |
| `press_inline_button(chat_id, message_id, button_text, button_index)` | Per premere un bottone inline (callback) | JSON con metadata `{response}` |
| `save_draft(chat_id, message, reply_to_msg_id)` | Per salvare una bozza in una chat | Testo: `"Draft saved to chat {id}."` |
| `get_drafts()` | Per ottenere tutte le bozze salvate | JSON: `{drafts: [{peer_id, message, date, reply_to_msg_id}], count}` |
| `clear_draft(chat_id)` | Per cancellare una bozza | Testo: `"Draft cleared from chat {id}."` |
| `create_poll(chat_id, question, options, multiple_choice, quiz_mode, ...)` | Per creare un sondaggio nativo Telegram | Testo: `"Poll created successfully in chat {id}."` |

### Contatti

| Strumento | Quando chiamarlo | Output |
|---|---|---|
| `list_contacts()` | Per ottenere la rubrica Telegram | JSON array: `[{id, name, username, phone}]` |
| `search_contacts(query)` | Per cercare un contatto per nome/username/telefono | JSON array: `[{id, name, username, phone}]` |
| `get_contact_ids()` | Per ottenere solo gli ID numerici dei contatti | Testo: `"Contact IDs: 123, 456, ..."` |
| `get_direct_chat_by_contact(contact_query)` | Per trovare la chat privata con un contatto | JSON array: `[{chat_id, contact, username, unread}]` |
| `get_contact_chats(contact_id)` | Per elencare tutte le chat (privata + gruppi comuni) con un contatto | JSON array: `[{chat_id, type, title, unread}]` |
| `get_last_interaction(contact_id)` | Per vedere gli ultimi messaggi scambiati con un contatto | JSON array: `[{date, from, text}]` |
| `add_contact(phone, first_name, last_name, username)` | Per aggiungere un contatto alla rubrica | Testo: `"Contact {name} added successfully."` |
| `delete_contact(user_id)` | Per rimuovere un contatto | Testo: `"Contact with user ID {id} deleted."` |
| `block_user(user_id)` | Per bloccare un utente | Testo: `"User {id} blocked."` |
| `unblock_user(user_id)` | Per sbloccare un utente | Testo: `"User {id} unblocked."` |
| `get_blocked_users()` | Per vedere la lista degli utenti bloccati | JSON array: `[{id, name, type, username}]` |
| `import_contacts(contacts)` | Per importare una lista di contatti | Testo: `"Imported {N} contacts."` |
| `export_contacts()` | Per esportare tutti i contatti in JSON | JSON array: `[{id, name, type, username, phone}]` |
| `send_contact(chat_id, phone_number, first_name, last_name)` | Per condividere un contatto in una chat | Testo: `"Contact sent to chat {id}."` |

### Gruppi e canali

| Strumento | Quando chiamarlo | Output |
|---|---|---|
| `create_group(title, user_ids)` | Per creare un nuovo gruppo con membri | Testo: `"Group created with ID: {id}"` |
| `create_channel(title, about, megagroup)` | Per creare un canale o supergruppo | Testo: `"Channel '{title}' created with ID: {id}"` |
| `invite_to_group(group_id, user_ids)` | Per invitare utenti in un gruppo/canale | Testo: `"Successfully invited {N} users to {title}"` |
| `leave_chat(chat_id)` | Per uscire da un gruppo o canale | Testo: `"Left channel/supergroup {name} (ID: {id})."` |
| `get_participants(chat_id, page, page_size)` | Per elencare i partecipanti (con paginazione, max 1000 per pagina) | JSON array: `[{id, name, username}]` + `"Page {N} (showing {M} participants)"` |
| `get_admins(chat_id)` | Per vedere gli amministratori | JSON array: `[{id, name, username}]` |
| `get_banned_users(chat_id)` | Per vedere gli utenti bannati | JSON array: `[{id, name, username}]` |
| `promote_admin(group_id, user_id, rights)` | Per promuovere un utente ad admin | Testo: `"Successfully promoted user {id} to admin in {title}"` |
| `demote_admin(group_id, user_id)` | Per rimuovere un utente da admin | Testo: `"Successfully demoted user {id} from admin in {title}"` |
| `edit_admin_rights(chat_id, user_id, ...)` | Per impostare diritti admin granulari | Testo: `"Admin rights updated for user {id} in chat {id}."` |
| `ban_user(chat_id, user_id)` | Per bannare un utente da un gruppo/canale | Testo: `"User {id} banned from chat {title} (ID: {id})."` |
| `unban_user(chat_id, user_id)` | Per rimuovere il ban di un utente | Testo: `"User {id} unbanned from chat {title} (ID: {id})."` |
| `set_default_chat_permissions(chat_id, ...)` | Per impostare i permessi predefiniti dei membri | Testo: `"Default permissions for chat {id} updated."` |
| `toggle_slow_mode(chat_id, seconds)` | Per attivare/disattivare la modalità lenta (supergruppi) | Testo: `"Slow mode enabled/disabled for chat {id}."` |
| `edit_chat_title(chat_id, title)` | Per cambiare il titolo di una chat/gruppo/canale | Testo: `"Chat {id} title updated to '{title}'."` |
| `edit_chat_photo(chat_id, file_path)` | Per cambiare la foto di una chat/gruppo/canale | Testo: `"Chat {id} photo updated from {path}."` |
| `edit_chat_about(chat_id, about)` | Per cambiare la descrizione di una chat (max 255 caratteri) | Testo: `"Chat {id} description updated."` |
| `delete_chat_photo(chat_id)` | Per rimuovere la foto di una chat | Testo: `"Chat {id} photo deleted."` |
| `get_invite_link(chat_id)` | Per ottenere il link d'invito di un gruppo/canale | Testo: URL del link d'invito |
| `export_chat_invite(chat_id)` | Per generare un nuovo link d'invito | Testo: URL del link d'invito |
| `join_chat_by_link(link)` | Per entrare in una chat tramite link d'invito | Testo: `"Successfully joined chat: {title}"` |
| `import_chat_invite(hash)` | Per entrare in una chat tramite hash d'invito | Testo: `"Successfully joined chat: {title}"` |
| `get_recent_actions(chat_id)` | Per vedere il registro admin recente (log moderazione) | JSON array di eventi sanitizzati |

### Media

| Strumento | Quando chiamarlo | Output |
|---|---|---|
| `send_file(chat_id, file_path, caption)` | Per inviare un file (o album se passi una lista di 2-10 path) | Testo: `"File sent to chat {id} from {path}."` |
| `send_album(chat_id, file_paths, caption)` | Per inviare più foto/video come album (2-10 file) | Testo: `"Album sent to chat {id} with {N} files."` |
| `download_media(chat_id, message_id, file_path)` | Per scaricare un media da un messaggio sul filesystem locale | Testo: `"Media downloaded to {path}."` |
| `send_voice(chat_id, file_path)` | Per inviare un messaggio vocale (file .ogg/.opus) | Testo: `"Voice message sent to chat {id} from {path}."` |
| `upload_file(file_path)` | Per caricare un file su Telegram e ottenere metadati | JSON: `{path, name, size, md5_checksum}` |
| `get_media_info(chat_id, message_id)` | Per ispezionare il tipo di media in un messaggio | Rappresentazione cruda dell'oggetto media Telethon |
| `get_sticker_sets()` | Per ottenere la lista di tutti i set di sticker | JSON array: `["nome set 1", "nome set 2", ...]` |
| `send_sticker(chat_id, file_path)` | Per inviare uno sticker (file .webp) | Testo: `"Sticker sent to chat {id} from {path}."` |
| `get_gif_search(query, limit)` | Per cercare GIF su Telegram | JSON array di document ID |
| `send_gif(chat_id, gif_id)` | Per inviare una GIF per document ID | Testo: `"GIF sent to chat {id}."` |

### Profilo

| Strumento | Quando chiamarlo | Output |
|---|---|---|
| `get_me()` | Per ottenere le informazioni del proprio account | JSON: `{id, name, type, username, phone}` |
| `update_profile(first_name, last_name, about)` | Per aggiornare nome/cognome/bio | Testo: `"Profile updated."` |
| `set_profile_photo(file_path)` | Per cambiare la foto profilo | Testo: `"Profile photo updated from {path}."` |
| `delete_profile_photo()` | Per rimuovere la foto profilo | Testo: `"Profile photo deleted."` |
| `get_full_user(username)` | Per ottenere il profilo completo di un utente (bio, compleanno, canale personale, conteggio chat comuni) | JSON: `{id, first_name, last_name, username, phone, bio, personal_channel, birthday, bot, verified, premium, common_chats_count}` |
| `get_user_photos(user_id, limit)` | Per ottenere gli ID delle foto profilo di un utente | JSON array di ID foto |
| `get_user_status(user_id)` | Per vedere se un utente è online | Testo: rappresentazione di `UserStatus` |
| `get_privacy_settings()` | Per vedere le impostazioni privacy (ultimo accesso) | Output crudo di Telethon |
| `set_privacy_settings(key, allow_users, disallow_users)` | Per modificare le impostazioni privacy | Testo: `"Privacy settings for {key} updated successfully."` |
| `get_bot_info(bot_username)` | Per ottenere info su un bot | JSON: `{bot_info: {id, username, first_name, last_name, is_bot, verified, about}}` |
| `set_bot_commands(bot_username, commands)` | Per impostare i comandi di un bot (solo account bot) | Testo: `"Bot commands set for {username}."` |

### Cartelle (Folders)

| Strumento | Quando chiamarlo | Output |
|---|---|---|
| `list_folders()` | Per scoprire tutte le cartelle/folder configurate | JSON: `{folders: [{id, title, emoticon, filters...}], count}` |
| `get_folder(folder_id)` | Per vedere i dettagli di una cartella (chat incluse/escluse/pinnate) | JSON: `{id, title, emoticon, included_chats, excluded_chats, pinned_chats}` |
| `create_folder(title, emoticon, chat_ids, ...)` | Per creare una nuova cartella (max 10, ID automatico) | JSON: `{success, folder_id, title, emoticon, included_chats_count}` |
| `add_chat_to_folder(folder_id, chat_id, pinned)` | Per aggiungere una chat a una cartella | Testo: `"Chat {id} added to folder {id} (pinned)."` |
| `remove_chat_from_folder(folder_id, chat_id)` | Per rimuovere una chat da una cartella | Testo: `"Chat {id} removed from folder {id}."` |
| `delete_folder(folder_id)` | Per eliminare una cartella (le chat restano) | Testo: `"Folder '{title}' (ID {id}) deleted. Chats are preserved."` |
| `reorder_folders(folder_ids)` | Per riordinare le cartelle | Testo: `"Folders reordered: [id1, id2, ...]"` |

### Eventi (incoming messages)

| Strumento | Quando chiamarlo | Output |
|---|---|---|
| `wait_for_new_message(timeout)` | Blocca in attesa di un nuovo messaggio privato in arrivo. Chiamalo quando vuoi essere notificato invece di polling | JSON: `{event: true, pending_chats: [{chat_id, name, username, count, last_message_id}]}` oppure `{event: false, reason: "timeout"}` |
| `wait_for_settled_message(settle_ms, max_wait_ms)` | Come `wait_for_new_message` ma con debounce: aspetta che l'utente smetta di scrivere prima di rispondere. Ideale per chatbot reattivi | JSON: `{event: true, chat_id, name, username, message_count, first_message_id, last_message_id, burst_seconds}` oppure `{event: false, reason: "timeout"}` |

### Account

| Strumento | Quando chiamarlo | Output |
|---|---|---|
| `list_accounts()` | Per vedere quali account Telegram sono configurati e il loro stato | Testo: `"{label}: {name} (+{phone}) — {status}"` per ogni account |

---

## Multi-account

Quando configuri più account (`TELEGRAM_SESSION_STRING_<LABEL>`), ogni strumento accetta `account=<label>`:

- **Read-only senza account**: eseguito su tutti in parallelo, risultati con prefisso `[label]`
- **Scrittura senza account**: errore con elenco disponibili

## Sicurezza

- **Modalità read-only**: `TELEGRAM_EXPOSED_TOOLS=read-only` espone solo strumenti con flag `readOnlyHint`
- **MCP Roots**: gli strumenti file richiedono directory consentite. Passale come argomento CLI: `python main.py /path/to/dir`
- **Sanitizzazione**: nomi, messaggi e bio vengono puliti prima di arrivare al modello AI (anti prompt injection)
- **Bearer token**: in deployment HTTP, Caddy protegge l'endpoint con token

## Variabili d'ambiente

| Variabile | Obbligatoria | Descrizione |
|---|---|---|
| `TELEGRAM_API_ID` | ✅ | API ID da my.telegram.org |
| `TELEGRAM_API_HASH` | ✅ | API Hash da my.telegram.org |
| `TELEGRAM_SESSION_STRING` | ✅ | Session string del tuo account |
| `TELEGRAM_SESSION_STRING_<LABEL>` | ❌ | Account aggiuntivo (multi-account) |
| `TELEGRAM_EXPOSED_TOOLS` | ❌ | `all` (default) o `read-only` |
| `MCP_TRANSPORT` | ❌ | `stdio` (default), `http`, `sse` |
| `MCP_HOST` | ❌ | Host HTTP (default `127.0.0.1`) |
| `MCP_PORT` | ❌ | Porta HTTP (default `8765`) |
| `MCP_BEARER_TOKEN` | ❌ | Token autenticazione HTTP |
| `TELEGRAM_PROXY_TYPE` | ❌ | `socks5`, `socks4`, `http`, `mtproxy` |

## Limiti

- Cold start HF Spaces: 20-40s (riconnessione MTProto)
- Rate limiting di Telegram
- L'userbot usa l'identità del tuo account personale
