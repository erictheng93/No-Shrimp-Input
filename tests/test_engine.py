"""不安裝到系統，直接用小狼毫的 rime.dll 部署方案並模擬打字。
用法: python -I tests/test_engine.py <rime.dll> <shared_data> <user_data>
"""
import ctypes as C, sys, time, os
if hasattr(sys.stdout, "reconfigure"): sys.stdout.reconfigure(encoding="utf-8")
dll, shared, user = (os.path.abspath(p) for p in sys.argv[1:4])

class Traits(C.Structure):
    _fields_ = [("data_size", C.c_int)] + [(n, C.c_char_p) for n in
        ("shared", "user", "dname", "dcode", "dver", "app")] + [("modules", C.c_void_p),
        ("min_log", C.c_int), ("log_dir", C.c_char_p), ("prebuilt", C.c_char_p), ("staging", C.c_char_p)]
class Commit(C.Structure): _fields_ = [("data_size", C.c_int), ("text", C.c_char_p)]
class Cand(C.Structure): _fields_ = [("text", C.c_char_p), ("comment", C.c_char_p), ("r", C.c_void_p)]
class Comp(C.Structure):
    _fields_ = [("length", C.c_int), ("cursor", C.c_int), ("s", C.c_int), ("e", C.c_int), ("preedit", C.c_char_p)]
class Menu(C.Structure):
    _fields_ = [("page_size", C.c_int), ("page_no", C.c_int), ("last", C.c_int), ("hl", C.c_int), ("n", C.c_int),
        ("cands", C.POINTER(Cand)), ("select_keys", C.c_char_p)]
class Ctx(C.Structure):
    _fields_ = [("data_size", C.c_int), ("comp", Comp), ("menu", Menu), ("preview", C.c_char_p), ("labels", C.c_void_p)]

def init(cls):
    o = cls(); o.data_size = C.sizeof(cls) - C.sizeof(C.c_int); return o

os.add_dll_directory(os.path.dirname(dll))
rime = C.CDLL(dll); rime.rime_get_api.restype = C.POINTER(C.c_void_p)
api = rime.rime_get_api()
# rime_api.h (librime 1.19.0) 中函式指標的順序；api[0] 是 data_size
ORDER = ("setup set_notification_handler initialize finalize start_maintenance is_maintenance_mode "
    "join_maintenance_thread deployer_initialize prebuild deploy deploy_schema deploy_config_file sync_user_data "
    "create_session find_session destroy_session cleanup_stale_sessions cleanup_all_sessions process_key "
    "commit_composition clear_composition get_commit free_commit get_context free_context get_status free_status "
    "set_option get_option set_property get_property get_schema_list free_schema_list get_current_schema select_schema").split()
def fn(name, res, *args): return C.CFUNCTYPE(res, *args)(api[1 + ORDER.index(name)])
I, S, P = C.c_int, C.c_size_t, C.c_void_p

os.makedirs(user + "/log", exist_ok=True)
t = init(Traits)
t.shared, t.user, t.dname, t.dcode, t.dver, t.app = (s.encode() for s in
    (shared, user, "Weasel", "Weasel", "0.18.0", "rime.test"))
t.log_dir = (user + "/log").encode()
events = []
HANDLER = C.CFUNCTYPE(None, P, S, C.c_char_p, C.c_char_p)
cb = HANDLER(lambda _, sid, k, v: events.append((k.decode(), v.decode())))
fn("setup", None, P)(C.byref(t)); fn("set_notification_handler", None, HANDLER, P)(cb, None)
fn("initialize", None, P)(C.byref(t))
t0 = time.time()
if fn("start_maintenance", I, I)(1): fn("join_maintenance_thread", None)()
print(f"部署 {time.time() - t0:.1f}s", [e for e in events if e[0] == "deploy"])
assert ("deploy", "success") in events and ("deploy", "failure") not in events

sid = fn("create_session", S)()
key, commit, free_commit = fn("process_key", I, S, I, I), fn("get_commit", I, S, P), fn("free_commit", I, P)
ctx, free_ctx = fn("get_context", I, S, P), fn("free_context", I, P)
select, clear = fn("select_schema", I, S, C.c_char_p), fn("clear_composition", None, S)
def feed(keys):
    out = ""
    for k in keys:
        handled = key(sid, ord(k), 0); c = init(Commit)
        if commit(sid, C.byref(c)): out += (c.text or b"").decode(); free_commit(C.byref(c))
        elif not handled: out += k
    return out
def cands():
    c = init(Ctx); ctx(sid, C.byref(c))
    r = [c.menu.cands[i].text.decode() for i in range(c.menu.n)]; free_ctx(C.byref(c)); return r

fails = 0
def check(schema, keys, want, how):
    global fails
    assert select(sid, schema.encode()), schema
    clear(sid); got = feed(keys)
    ok = got == want if how == "commit" else want in cands()
    shown = repr(got) if how == "commit" else cands()
    fails += not ok
    print("PASS" if ok else "FAIL", schema, repr(keys), "期望", want, "得到", shown)
    clear(sid)

check("liur", "a ", "對", "commit")
check("liur", "aa ", "寸", "commit")
check("liur", "aaa ", "鑫", "commit")
check("liur", "aaa1", "龘", "commit")        # 候選由 0 起算
check("liur", "aaf", "錢", "cand")
check("liur", "liu", "嘸蝦米", "cand")       # 自訂詞
check("liu_bpmf", "su3", "你", "cand")       # ㄋㄧˇ
check("liu_pinyin", "nihao", "你好", "cand")
check("easy_en", "appl", "apple", "cand")
print("失敗數", fails)
fn("destroy_session", I, S)(sid); fn("finalize", None)()
sys.exit(bool(fails))
