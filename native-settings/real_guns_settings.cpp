// Realistic Guns settings: three switches for the Mods page of Native Settings (VISE plugin, GTA VI 1.0.2.1).
//
// Native Settings writes plugins\RealisticGuns.ini. A Luau script cannot read a file, so this plugin does:
//   names, smoke: sent to the scripts with the events they already listen to, right away and in the running game;
//   sounds of guns: the silent .awc files of the guns are moved aside when the game starts, so the game keeps its own
//           sounds. The sound script turns them off gun by gun while its own sounds are on: that works right away;
//   sounds of explosions: they cannot be turned off that way, so their silent files are moved aside or put back when the
//           game starts, before VISE's file loader looks at them.
// This file must keep a name that sorts before vise-luau.asi and vise-vfs.asi: VISE loads plugins in that order.
#define NOMINMAX
#include <windows.h>
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>
#include "vise.h"

static const char NAMES[] = "real_guns:names", SMOKE[] = "real_guns:smoke", SOUNDS[] = "real_guns:sounds";
static const vise_host_api_v1* volatile g_host = 0;
static vise_handle_t g_tick = {0, 0}, g_event[2] = {{0, 0}, {0, 0}};
static std::wstring g_root, g_ini;  // the folder of the game, with a backslash; the settings
static bool g_names = true, g_smoke = true, g_sounds = true;
static bool g_live = false, g_booms = true;  // the gun files are aside; the explosion files are in place
static ULONGLONG g_next = 0;
static FILETIME g_seen = {0, 0};
static int g_repeats = 0;  // the scripts can load after us: the first sends are repeated

static vise_str_view_t view(const char* s) { return {s, strlen(s)}; }
static void say(int level, const std::string& s) {
    const vise_host_api_v1* h = g_host;
    if (h && h->log) h->log(h->ctx, (vise_log_level_t)level, view(("[Real Guns settings] " + s).c_str()));
}
static bool exists(const std::wstring& p) { return GetFileAttributesW(p.c_str()) != INVALID_FILE_ATTRIBUTES; }

// ---- the .ini: "key = value" lines, sections do not matter ----
static bool read_ini(std::string* out) {
    out->clear();
    HANDLE f = CreateFileW(g_ini.c_str(), GENERIC_READ, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, 0, OPEN_EXISTING, 0, 0);
    if (f == INVALID_HANDLE_VALUE) return false;
    char b[4096]; DWORD n = 0; bool ok;
    while ((ok = ReadFile(f, b, sizeof b, &n, 0) != 0) && n && out->size() < 65536) out->append(b, n);
    CloseHandle(f);
    return ok;
}
static std::string trim(const std::string& s) {
    const size_t a = s.find_first_not_of(" \t\r\xEF\xBB\xBF"), b = s.find_last_not_of(" \t\r");
    return a == std::string::npos ? "" : s.substr(a, b - a + 1);
}
// Where the value of a key is in the text.
static bool find_value(const std::string& text, const char* key, size_t* at, size_t* length) {
    for (size_t from = 0; from < text.size();) {
        size_t end = text.find('\n', from); if (end == std::string::npos) end = text.size();
        const std::string line = text.substr(from, end - from); const size_t eq = line.find('=');
        if (eq != std::string::npos && _stricmp(trim(line.substr(0, eq)).c_str(), key) == 0) {
            const std::string value = trim(line.substr(eq + 1));
            *at = from + (value.empty() ? eq + 1 : line.find(value, eq + 1)); *length = value.size();
            return true;
        }
        from = end + 1;
    }
    return false;
}
static bool setting(const std::string& text, const char* key, bool otherwise) {
    size_t at, n; if (!find_value(text, key, &at, &n)) return otherwise;
    const std::string v = text.substr(at, n);
    if (v == "0" || !_stricmp(v.c_str(), "false") || !_stricmp(v.c_str(), "off")) return false;
    if (v == "1" || !_stricmp(v.c_str(), "true") || !_stricmp(v.c_str(), "on")) return true;
    return otherwise;
}
// A choice made in the mod's own menu goes to the file too, so that both menus say the same.
static void keep(const char* key, bool value) {
    std::string text; if (!read_ini(&text) && exists(g_ini)) return;
    size_t at, n;
    if (find_value(text, key, &at, &n)) text.replace(at, n, value ? "1" : "0");
    else { if (!text.empty() && text.back() != '\n') text += "\r\n"; text += std::string(key) + (value ? " = 1\r\n" : " = 0\r\n"); }
    const std::wstring part = g_ini + L".tmp"; FILE* f = _wfopen(part.c_str(), L"wb"); if (!f) return;
    const bool ok = fwrite(text.data(), 1, text.size(), f) == text.size();
    if (fclose(f) != 0 || !ok || !MoveFileExW(part.c_str(), g_ini.c_str(), MOVEFILE_REPLACE_EXISTING)) DeleteFileW(part.c_str());
}

// ---- the sounds, while the game starts ----
struct Move { std::wstring from, to; };
static void list(std::vector<Move>* out, const std::wstring& from, const std::wstring& to, const wchar_t* pattern) {
    WIN32_FIND_DATAW d; HANDLE f = FindFirstFileW((from + pattern).c_str(), &d); if (f == INVALID_HANDLE_VALUE) return;
    do if (!(d.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY)) out->push_back({from + d.cFileName, to + d.cFileName}); while (FindNextFileW(f, &d));
    FindClose(f);
}
static bool place_sounds(bool on) {
    const std::wstring off = g_root + L"real_guns_off\\", live = g_root + L"mods\\audio\\sfx\\", script = g_root + L"scripts\\";
    std::vector<Move> aside, back;
    for (const wchar_t* bank : {L"core.weapons\\", L"core.resident\\"}) {
        list(&aside, live + bank, off + bank, L"gun_*.awc");
        if (on) list(&back, off + bank, live + bank, L"explosions*.awc"); else list(&aside, live + bank, off + bank, L"explosions*.awc");
    }
    list(&back, off, script, L"real_guns_sound.luau");  // set aside by version 1.0
    if (aside.empty() && back.empty()) return true;
    for (const wchar_t* d : {L"mods", L"mods\\audio", L"mods\\audio\\sfx", L"mods\\audio\\sfx\\core.weapons", L"mods\\audio\\sfx\\core.resident"}) CreateDirectoryW((g_root + d).c_str(), 0);
    for (const wchar_t* d : {L"", L"core.weapons", L"core.resident"}) CreateDirectoryW((off + d).c_str(), 0);
    std::vector<Move> done; DWORD why = 0;
    for (int put_back = 0; put_back < 2 && !why; put_back++)
        for (const Move& m : put_back ? back : aside) {
            // Put back: a file that is already there came with an update, it stays. Set aside: the newest one is kept.
            if (put_back && exists(m.to)) continue;
            if (!MoveFileExW(m.from.c_str(), m.to.c_str(), put_back ? 0 : MOVEFILE_REPLACE_EXISTING)) { why = GetLastError(); break; }
            done.push_back(m);
        }
    if (why) {  // all or nothing: half of the files would mean silent or doubled guns
        for (size_t i = done.size(); i--;) MoveFileExW(done[i].to.c_str(), done[i].from.c_str(), 0);
        say(VISE_LOG_WARN, "the sound files could not be moved, nothing changed (Windows error " + std::to_string(why) + ")");
        return false;
    }
    say(VISE_LOG_INFO, "sound files: " + std::to_string(done.size()) + " moved, explosions " + (on ? "real" : "of the game"));
    return true;
}

// ---- the choices, in the running game ----
static void send() {
    const vise_host_api_v1* h = g_host; if (!h) return;
    h->emit_event(h->ctx, view(NAMES), view(g_names ? "{\"original\":false}" : "{\"original\":true}"), VISE_EVENT_EMIT_DEFERRED);
    h->emit_event(h->ctx, view(SMOKE), view(g_smoke ? "{\"on\":true}" : "{\"on\":false}"), VISE_EVENT_EMIT_DEFERRED);
    if (!g_live) return;
    const std::string sounds = std::string("{\"on\":") + (g_sounds ? "true" : "false") + ",\"explosions\":" + (g_booms ? "true" : "false") + "}";
    h->emit_event(h->ctx, view(SOUNDS), view(sounds.c_str()), VISE_EVENT_EMIT_DEFERRED);
}
static void load() {
    WIN32_FILE_ATTRIBUTE_DATA d; if (!GetFileAttributesExW(g_ini.c_str(), GetFileExInfoStandard, &d) || !CompareFileTime(&d.ftLastWriteTime, &g_seen)) return;
    std::string text; if (!read_ini(&text)) return;  // being written: next time
    g_seen = d.ftLastWriteTime;
    const bool names = setting(text, "names", g_names), smoke = setting(text, "smoke", g_smoke), sounds = setting(text, "sounds", g_sounds);
    if (names == g_names && smoke == g_smoke && sounds == g_sounds) return;
    g_names = names; g_smoke = smoke; g_sounds = sounds;
    say(VISE_LOG_INFO, std::string("names ") + (names ? "real" : "original") + ", smoke " + (smoke ? "on" : "off") + ", gun sounds " + (sounds ? "real" : "of the game"));
    if (g_tick.id) send();
}
static void VISE_CALL on_tick(void*, double) {
    const ULONGLONG now = GetTickCount64(); if (now < g_next) return;
    g_next = now + 500; load();
    if (g_repeats > 0 && --g_repeats % 4 == 0) send();
}
static void VISE_CALL on_choice(void* which, vise_str_view_t, vise_str_view_t payload) {
    const std::string p = payload.data ? std::string(payload.data, payload.len) : "";
    const bool yes = p.find("true") != std::string::npos; if (!yes && p.find("false") == std::string::npos) return;
    const bool names = which == (void*)NAMES, value = names ? !yes : yes; bool& mine = names ? g_names : g_smoke;
    if (value == mine) return;
    mine = value; keep(names ? "names" : "smoke", value);
}

VISE_PLUGIN_ENTRY(const vise_host_api_v1* host, vise_plugin_info_v1* info) {
    if (!host || !info) return VISE_ERR_INVALID_ARG;
    if (host->abi_major != VISE_ABI_MAJOR || host->abi_minor < 3 || host->size < offsetof(vise_host_api_v1, emit_event) + sizeof(void*)) return VISE_ERR_ABI_MISMATCH;
    *info = {sizeof *info, VISE_ABI_MAJOR, 3, view("Realistic Guns settings"), view("1.1.0"), view("JGtm")};
    HMODULE self = 0; wchar_t path[1024];
    GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT | GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS, (LPCWSTR)&on_tick, &self);
    const DWORD n = GetModuleFileNameW(self, path, 1024); if (!n || n >= 1024) return VISE_ERR_UNAVAILABLE;
    std::wstring dir(path); dir.resize(dir.rfind(L'\\') + 1);
    const size_t hot = dir.find(L"\\.vise-hot\\"); if (hot != std::wstring::npos) dir.resize(hot + 1);  // VISE's plugin watch loads a copy from there
    g_ini = dir + L"RealisticGuns.ini"; g_root = dir.substr(0, dir.rfind(L'\\', dir.size() - 2) + 1);
    g_host = host; g_tick = {0, 0}; g_seen = {0, 0}; g_names = g_smoke = g_sounds = g_booms = true; g_live = false;
    std::string text; const bool have = read_ini(&text);
    if (have || !exists(g_ini)) { const bool on = setting(text, "sounds", true); g_live = place_sounds(on); g_booms = on; }  // a file we cannot read changes nothing
    load();
    if (host->register_tick(host->ctx, on_tick, 0, &g_tick) != VISE_OK) { say(VISE_LOG_WARN, "off: VISE refused the tick"); g_tick = {0, 0}; return VISE_OK; }
    host->subscribe_event(host->ctx, view(NAMES), on_choice, (void*)NAMES, &g_event[0]);
    host->subscribe_event(host->ctx, view(SMOKE), on_choice, (void*)SMOKE, &g_event[1]);
    g_repeats = have || g_live ? 60 : 0;  // half a minute
    return VISE_OK;
}
VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1*) {
    const vise_host_api_v1* h = g_host; if (!h) return;
    if (g_tick.id) h->unregister_tick(h->ctx, g_tick);
    for (vise_handle_t& e : g_event) { if (e.id) h->unsubscribe_event(h->ctx, e); e = {0, 0}; }
    g_tick = {0, 0}; g_host = 0;
}
