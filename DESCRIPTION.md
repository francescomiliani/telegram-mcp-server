# Telegram MCP Server

Server MCP (Model Context Protocol) che espone l'API di Telegram come strumenti MCP, utilizzabile da client AI come Claude Code, Codex e altri.

## Come funziona

Il server si connette a Telegram tramite **MTProto** (libreria Telethon) usando il tuo account Telegram personale (**userbot**, non un bot). Parla il protocollo MCP su **streamable HTTP** o **stdio**, esponendo oltre 80 strumenti per leggere, cercare e interagire con chat, messaggi, contatti, canali, gruppi, media e molto altro.

## Architettura

```
Client AI ──MCP──▶ Server Telegram MCP ──MTProto──▶ Telegram
```

- Trasporto: streamable HTTP (default) o stdio
- Autenticazione: session string del tuo account Telegram (generata via QR code)
- Multi-account: supporto nativo per più account Telegram tramite suffisso `_<LABEL>`
- Proxy: supporto SOCKS4/5, HTTP, MTProxy
- Modalità read-only: attivabile via `TELEGRAM_EXPOSED_TOOLS=read-only`

## Strumenti principali

### Chat
- `list_chats`, `get_chat`, `search_public_chats`, `resolve_username`
- `subscribe_public_channel`, `mute_chat`, `unmute_chat`, `archive_chat`, `unarchive_chat`
- `list_topics`, `create_forum_topic` (forum di supergruppi)

### Messaggi
- `send_message`, `reply_to_message`, `forward_message`, `forward_messages`
- `list_messages`, `search_messages`, `search_global`
- `get_history`, `get_message_context`, `get_pinned_messages`
- `edit_message`, `delete_message`, `delete_messages_bulk`, `delete_chat_history`
- `pin_message`, `unpin_message`, `mark_as_read`
- `send_scheduled_message`, `get_scheduled_messages`, `delete_scheduled_message`
- `send_reaction`, `remove_reaction`, `get_message_reactions`
- `list_inline_buttons`, `press_inline_button`
- `save_draft`, `get_drafts`, `clear_draft`
- `create_poll`
- `get_message_read_by`, `get_message_link`

### Contatti
- `list_contacts`, `search_contacts`, `add_contact`, `delete_contact`
- `block_user`, `unblock_user`, `get_blocked_users`
- `get_direct_chat_by_contact`, `get_contact_chats`, `get_last_interaction`

### Gruppi e canali
- `create_group`, `create_channel`, `invite_to_group`, `leave_chat`
- `get_participants`, `get_admins`, `get_banned_users`
- `promote_admin`, `demote_admin`, `edit_admin_rights`
- `ban_user`, `unban_user`, `set_default_chat_permissions`, `toggle_slow_mode`
- `edit_chat_title`, `edit_chat_photo`, `edit_chat_about`, `delete_chat_photo`
- `get_invite_link`, `join_chat_by_link`, `export_chat_invite`, `import_chat_invite`
- `get_recent_actions`

### Media
- `send_file`, `send_album`, `send_voice`, `send_sticker`, `send_gif`, `send_contact`
- `download_media`, `upload_file`
- `get_media_info`, `get_sticker_sets`, `get_gif_search`

### Profilo
- `get_me`, `update_profile`, `set_profile_photo`, `delete_profile_photo`
- `get_full_user`, `get_user_photos`, `get_user_status`
- `get_privacy_settings`, `set_privacy_settings`
- `get_bot_info`, `set_bot_commands`

### Cartelle (folders)
- `list_folders`, `get_folder`, `create_folder`, `delete_folder`
- `add_chat_to_folder`, `remove_chat_from_folder`, `reorder_folders`

### Eventi (incoming messages)
- `wait_for_new_message` — attendi un nuovo messaggio privato in arrivo (blocking)
- `wait_for_settled_message` — attendi con debounce: una raffica di messaggi viene aggregata in un singolo evento

### Account
- `list_accounts` — elenca tutti gli account Telegram configurati

## Sicurezza

- Lettura/scrittura basata sul tuo account Telegram personale
- Modalità read-only disponibile per limitare i rischi
- Bearer token authentication a livello HTTP
- Sanitizzazione automatica di tutti i contenuti generati dagli utenti (anti prompt injection)
- Controllo dei path per strumenti che leggono/scrivono file locali (MCP Roots)
