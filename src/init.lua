local ffi = require("ffi")

ffi.cdef [[
  typedef struct git_repository git_repository;
  typedef struct git_commit     git_commit;
  typedef struct git_object     git_object;
  typedef struct git_reference  git_reference;

  typedef struct {
    char *name;
    char *email;
    struct {
      int64_t time;
      int offset;
      char sign;
    } when;
  } git_signature;

  typedef struct git_index      git_index;
  typedef struct git_remote     git_remote;
  typedef struct git_submodule  git_submodule;

  typedef struct { unsigned char id[20]; } git_oid;
  typedef struct { const char *message; int klass; } git_error;

  typedef struct { unsigned int version; unsigned int checkout_strategy; char _rest[136]; } git_checkout_options;

  typedef struct {
    unsigned int total_objects;
    unsigned int indexed_objects;
    unsigned int received_objects;
    unsigned int local_objects;
    unsigned int total_deltas;
    unsigned int indexed_deltas;
    size_t received_bytes;
  } git_indexer_progress;

  typedef struct {
    unsigned int version;
    char _pad0[4];
    char _sideband[8];
    char _completion[8];
    char _credentials[8];
    char _certcheck[8];
    int (*transfer_progress)(const git_indexer_progress *, void *);
    char _rest[80];
  } git_remote_callbacks;

  /* git_fetch_options — layout verified against libgit2 headers on 64-bit. */
  typedef struct {
    int version;
    char _pad0[4];
    git_remote_callbacks callbacks;
    int prune;
    unsigned int update_fetchhead;
    int download_tags;
    char _pad1[4];
    char _proxy[40];
    int depth;
    char _rest[20];
  } git_fetch_options;

  /* git_clone_options — fetch_opts embedded at offset 152, checkout_branch
     at offset 376 (matches the former opaque char _[376] + pointer layout). */
  typedef struct {
    unsigned int version;
    char _pad0[4];
    char _checkout_opts[144];
    git_fetch_options fetch_opts;
    int bare;
    int local;
    const char *checkout_branch;
    char _rest[32];
  } git_clone_options;

  /* git_submodule_update_options — fetch_opts embedded at offset 152;
     explicit trailing _pad1 keeps sizeof at 376 to match the C ABI. */
  typedef struct {
    unsigned int version;
    char _pad0[4];
    char _checkout_opts[144];
    git_fetch_options fetch_opts;
    int allow_fetch;
    char _pad1[4];
  } git_submodule_update_options;

  const git_error *git_error_last(void);
  int  git_libgit2_init(void);
  int  git_libgit2_shutdown(void);
  int  git_libgit2_opts(int opt, ...);

  int  git_fetch_options_init(git_fetch_options *opts, unsigned int version);
  int  git_clone_options_init(git_clone_options *opts, unsigned int version);
  int  git_clone(git_repository **out, const char *url, const char *local_path, const git_clone_options *options);

  int  git_submodule_update_options_init(git_submodule_update_options *opts, unsigned int version);
  int  git_submodule_foreach(git_repository *repo, int (*cb)(git_submodule *sm, const char *name, void *payload), void *payload);
  int  git_submodule_update(git_submodule *submodule, int init, git_submodule_update_options *options);
  void git_submodule_free(git_submodule *submodule);

  typedef struct { char *ptr; size_t reserved; size_t size; } git_buf;

  int  git_repository_open(git_repository **out, const char *path);
  int  git_repository_discover(git_buf *out, const char *start_path, int across_fs, const char *ceiling_dirs);
  void git_buf_dispose(git_buf *buffer);
  int  git_repository_init(git_repository **out, const char *path, unsigned is_bare);
  void git_repository_free(git_repository *repo);
  int  git_repository_is_bare(git_repository *repo);
  const char *git_repository_path(git_repository *repo);
  const char *git_repository_workdir(git_repository *repo);
  int  git_repository_head(git_reference **out, git_repository *repo);
  int  git_repository_head_unborn(git_repository *repo);
  int  git_repository_index(git_index **out, git_repository *repo);

  void           git_reference_free(git_reference *ref);
  const git_oid *git_reference_target(const git_reference *ref);

  void git_oid_tostr(char *out, size_t n, const git_oid *oid);
  int  git_oid_fromstr(git_oid *out, const char *str);

  int            git_commit_lookup(git_commit **out, git_repository *repo, const git_oid *id);
  void           git_commit_free(git_commit *commit);
  const char    *git_commit_message(const git_commit *commit);
  const char    *git_commit_summary(const git_commit *commit);
  const git_oid *git_commit_id(const git_commit *commit);
  const git_oid *git_commit_parent_id(const git_commit *commit, unsigned int n);
  unsigned int   git_commit_parentcount(const git_commit *commit);
  int64_t        git_commit_time(const git_commit *commit);
  const git_signature *git_commit_author(const git_commit *commit);
  const git_signature *git_commit_committer(const git_commit *commit);

  int  git_index_add_bypath(git_index *index, const char *path);
  int  git_index_remove_bypath(git_index *index, const char *path);
  int  git_index_write(git_index *index);
  int  git_index_write_tree(git_oid *out, git_index *index);
  void git_index_free(git_index *index);

  int  git_revparse_single(git_object **out, git_repository *repo, const char *spec);
  void git_object_free(git_object *obj);
  const git_oid *git_object_id(const git_object *obj);

  int  git_remote_lookup(git_remote **out, git_repository *repo, const char *name);
  int  git_remote_fetch(git_remote *remote, const void *refspecs, const git_fetch_options *opts, const char *reflog_message);
  void git_remote_free(git_remote *remote);
  const char *git_remote_url(const git_remote *remote);
  int  git_remote_create_detached(git_remote **out, const char *url);
  int  git_remote_connect(git_remote *remote, int direction, const void *callbacks, const void *proxy_opts, const void *custom_headers);
  int  git_remote_ls(void *out, size_t *size, git_remote *remote);
  void git_remote_disconnect(git_remote *remote);

  typedef struct {
    int local;
    git_oid oid;
    git_oid loid;
    char *name;
    char *symref_target;
  } git_remote_head;

  const char *git_reference_shorthand(const git_reference *ref);

  int  git_checkout_options_init(git_checkout_options *opts, unsigned int version);
  int  git_checkout_head(git_repository *repo, const git_checkout_options *opts);
  int  git_checkout_tree(git_repository *repo, const git_object *treeish, const git_checkout_options *opts);
  int  git_repository_set_head_detached(git_repository *repo, const git_oid *commitish);

  int  git_reset(git_repository *repo, const git_object *target, int reset_type, const git_checkout_options *checkout_opts);

  void git_libgit2_version(int *major, int *minor, int *rev);

  typedef struct { git_commit     *ptr; } git2_commit_t;
  typedef struct { git_repository *ptr; } git2_repo_t;
]]

local here = debug.getinfo(1, "S").source:sub(2):match("(.*[/\\])") or ""
local libName = jit.os == "Windows" and "git2.dll" or (jit.os == "OSX" and "libgit2.dylib" or "libgit2.so")

local lib = ffi.load(here .. libName)
lib.git_libgit2_init()

-- libgit2's mbedTLS backend starts with no CA store: it loads certificates only
-- from a path baked in at build time (GIT_DEFAULT_CERT_LOCATION, none here) or
-- from GIT_OPT_SET_SSL_CERT_LOCATIONS. Pick the machine's store at runtime with
-- the same candidates curl-sys's applyCa uses, so a cross build never bakes the
-- build machine's /etc/ssl into the binary.

---@param path string
---@return boolean
local function isFile(path)
	local file = io.open(path, "rb")
	if file == nil then return false end
	local readable = file:read(1) ~= nil
	file:close()
	return readable
end

---@param path string
---@return boolean
local function isDir(path)
	local file = io.open(path, "rb")
	if file == nil then return false end
	file:close()
	return true
end

if jit.os ~= "Windows" then
	local ANDROID_CA_DIRS = { "/apex/com.android.conscrypt/cacerts", "/system/etc/security/cacerts" }
	local CA_FILE_CANDIDATES = {
		"/etc/ssl/certs/ca-certificates.crt",
		"/etc/pki/tls/certs/ca-bundle.crt",
		"/etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem",
		"/usr/local/share/certs/ca-root-nss.crt",
		"/etc/ssl/ca-bundle.pem",
		"/etc/ssl/cert.pem",
	}

	local isAndroid = rawget(_G, "LDE_ANDROID_APP") ~= nil or os.getenv("ANDROID_ROOT") ~= nil
		or isDir(ANDROID_CA_DIRS[1]) or isDir(ANDROID_CA_DIRS[2])

	local caFile
	local caPath
	local envFile = os.getenv("CURL_CA_BUNDLE")
	if envFile == nil or envFile == "" then envFile = os.getenv("SSL_CERT_FILE") end
	local envDir = os.getenv("CURL_CA_PATH")
	if envDir == nil or envDir == "" then envDir = os.getenv("SSL_CERT_DIR") end

	if envFile ~= nil and isFile(envFile) then
		caFile = envFile
	elseif isAndroid then
		for _, dir in ipairs(ANDROID_CA_DIRS) do
			if isDir(dir) then
				caPath = dir
				break
			end
		end
		-- Termux without an Android system image (e.g. the termux-docker CI container) still ships
		-- its own maintained bundle under $PREFIX.
		if caPath == nil then
			local prefix = os.getenv("PREFIX")
			if prefix == nil or prefix == "" then prefix = "/data/data/com.termux/files/usr" end
			local termuxBundle = prefix .. "/etc/tls/cert.pem"
			if isFile(termuxBundle) then caFile = termuxBundle end
		end
	else
		for _, candidate in ipairs(CA_FILE_CANDIDATES) do
			if isFile(candidate) then
				caFile = candidate
				break
			end
		end

		if caFile == nil then
			if envDir ~= nil and isDir(envDir) then
				caPath = envDir
			elseif isDir("/etc/ssl/certs") then
				caPath = "/etc/ssl/certs"
			end
		end
	end

	-- GIT_OPT_SET_SSL_CERT_LOCATIONS = 12 in git_libgit2_opt_t.
	if caFile ~= nil then
		lib.git_libgit2_opts(12, caFile, ffi.cast("const char *", nil))
	elseif caPath ~= nil then
		lib.git_libgit2_opts(12, ffi.cast("const char *", nil), caPath)
	end
end

-- phantom types

---@class git2.ffi.Oid: ffi.cdata*
---@class git2.ffi.Repository: ffi.cdata*
---@class git2.ffi.Commit: ffi.cdata*
---@class git2.ffi.Object: ffi.cdata*
---@class git2.ffi.Reference: ffi.cdata*
---@class git2.ffi.Index: ffi.cdata*
---@class git2.ffi.Remote: ffi.cdata*
---@class git2.ffi.Progress: ffi.cdata*
---@field total_objects integer
---@field indexed_objects integer
---@field received_objects integer
---@field local_objects integer
---@field total_deltas integer
---@field indexed_deltas integer
---@field received_bytes integer

---@class git2.ffi.Signature: ffi.cdata*

---@class git2.ffi.Buf # git_buf: libgit2-owned string buffer, disposed by the caller
---@field ptr any # char*, NUL-terminated

-- ffi type constructors

---@type fun(): git2.ffi.Oid
local Oid = ffi.typeof("git_oid")
---@type fun(): ffi.cdata*
local OidBuf = ffi.typeof("char[41]")
---@type fun(): ffi.cdata*
local IntPtr = ffi.typeof("int[1]")
---@type fun(): ffi.cdata*
local RepositoryPtr = ffi.typeof("git_repository*[1]")
---@type fun(): ffi.cdata*
local CommitPtr = ffi.typeof("git_commit*[1]")
---@type fun(): ffi.cdata*
local ObjectPtr = ffi.typeof("git_object*[1]")
---@type fun(): ffi.cdata*
local ReferencePtr = ffi.typeof("git_reference*[1]")
---@type fun(): ffi.cdata*
local IndexPtr = ffi.typeof("git_index*[1]")
---@type fun(): ffi.cdata*
local RemotePtr = ffi.typeof("git_remote*[1]")
---@type fun(): git2.ffi.Buf
local Buf = ffi.typeof("git_buf")
---@type fun(): ffi.cdata*
local CheckoutOptions = ffi.typeof("git_checkout_options")
---@type fun(): ffi.cdata*
local FetchOptions = ffi.typeof("git_fetch_options")
---@type fun(): ffi.cdata*
local CloneOptions = ffi.typeof("git_clone_options")
---@type fun(): ffi.cdata*
local SubmoduleUpdateOptions = ffi.typeof("git_submodule_update_options")

-- value types

---@class git2.Sig
---@field name string
---@field email string
---@field time integer

-- helpers

local function git_err()
	local e = lib.git_error_last()
	return (e ~= nil and e.message ~= nil) and ffi.string(e.message) or "unknown git2 error"
end

---@param oid git2.ffi.Oid
local function oidStr(oid)
	local buf = OidBuf()
	lib.git_oid_tostr(buf, 41, oid)
	return ffi.string(buf)
end

---@param sig git2.ffi.Signature
local function wrapSig(sig)
	return { name = ffi.string(sig.name), email = ffi.string(sig.email), time = tonumber(sig.when.time) }
end

local state = {
	alive = true
}

-- Commit — ffi object wrapping git_commit*

---@class git2.Commit: ffi.cdata*
---@field ptr ffi.ptr<git_commit>?
---@field id string
---@field message string
---@field summary string
---@field author git2.Sig
---@field committer git2.Sig
---@field time integer
---@field parents string[]

local Commit = ffi.metatype("git2_commit_t", {
	__index = function(self, key)
		---@cast self git2.Commit
		local c = self.ptr
		---@format disable-next
		if     key == "id"        then return oidStr(lib.git_commit_id(c))
		elseif key == "message"   then return ffi.string(lib.git_commit_message(c))
		elseif key == "summary"   then return ffi.string(lib.git_commit_summary(c))
		elseif key == "author"    then return wrapSig(lib.git_commit_author(c))
		elseif key == "committer" then return wrapSig(lib.git_commit_committer(c))
		elseif key == "time"      then return tonumber(lib.git_commit_time(c))
		elseif key == "parents"   then
			local parents = {}
			for i = 0, tonumber(lib.git_commit_parentcount(c)) - 1 do
				parents[i + 1] = oidStr(lib.git_commit_parent_id(c, i))
			end
			return parents
		end
	end,
	__gc = function(self)
		---@cast self git2.Commit
		local ptr = self.ptr
		if state.alive and ptr ~= nil then
			lib.git_commit_free(ptr)
			self.ptr = nil
		end
	end
})

-- Repo — ffi object wrapping git_repository*

---@class git2.Repo: ffi.cdata*
---@field ptr ffi.ptr<git_repository>?
local RepoMethods = {}

local Repo = ffi.metatype("git2_repo_t", {
	__index = RepoMethods,
	__gc = function(self)
		---@cast self git2.Repo
		local ptr = self.ptr
		if state.alive and ptr ~= nil then
			lib.git_repository_free(ptr)
			self.ptr = nil
		end
	end
})

function RepoMethods:path()
	return ffi.string(assert(lib.git_repository_path(self.ptr)))
end

function RepoMethods:workdir()
	local p = lib.git_repository_workdir(self.ptr)
	return p ~= nil and ffi.string(p) or nil
end

function RepoMethods:isBare()
	return lib.git_repository_is_bare(self.ptr) == 1
end

function RepoMethods:headUnborn()
	return lib.git_repository_head_unborn(self.ptr) == 1
end

---@return string?, string?
function RepoMethods:head()
	local ref = ReferencePtr()
	local code = lib.git_repository_head(ref, self.ptr)
	if code ~= 0 then return nil, git_err() end

	local sha = oidStr(lib.git_reference_target(ref[0]))
	lib.git_reference_free(ref[0])
	return sha
end

---@param sha string
---@return git2.Commit?, string?
function RepoMethods:commitLookup(sha)
	local oid = Oid()
	local code = lib.git_oid_fromstr(oid, sha)
	if code ~= 0 then return nil, git_err() end

	local cp = CommitPtr()
	code = lib.git_commit_lookup(cp, self.ptr, oid)
	if code ~= 0 then return nil, git_err() end

	return Commit(cp[0])
end

---@param spec string
---@return string?, string?
function RepoMethods:revparse(spec)
	local op = ObjectPtr()
	local code = lib.git_revparse_single(op, self.ptr, spec)
	if code ~= 0 then return nil, git_err() end

	local sha = oidStr(lib.git_object_id(op[0]))
	lib.git_object_free(op[0])
	return sha
end

---@param relpath string
---@return true?, string?
function RepoMethods:indexAdd(relpath)
	local ip = IndexPtr()
	local code = lib.git_repository_index(ip, self.ptr)
	if code ~= 0 then return nil, git_err() end

	code = lib.git_index_add_bypath(ip[0], relpath)
	lib.git_index_free(ip[0])
	if code ~= 0 then return nil, git_err() end

	return true
end

---@param relpath string
---@return true?, string?
function RepoMethods:indexRemove(relpath)
	local ip = IndexPtr()
	local code = lib.git_repository_index(ip, self.ptr)
	if code ~= 0 then return nil, git_err() end

	code = lib.git_index_remove_bypath(ip[0], relpath)
	lib.git_index_free(ip[0])
	if code ~= 0 then return nil, git_err() end

	return true
end

---@return true?, string?
function RepoMethods:indexWrite()
	local ip = IndexPtr()
	local code = lib.git_repository_index(ip, self.ptr)
	if code ~= 0 then return nil, git_err() end

	code = lib.git_index_write(ip[0])
	lib.git_index_free(ip[0])
	if code ~= 0 then return nil, git_err() end

	return true
end

---@return string?, string?
function RepoMethods:indexWriteTree()
	local ip = IndexPtr()
	local code = lib.git_repository_index(ip, self.ptr)
	if code ~= 0 then return nil, git_err() end

	local oid = Oid()
	code = lib.git_index_write_tree(oid, ip[0])
	lib.git_index_free(ip[0])
	if code ~= 0 then return nil, git_err() end

	return oidStr(oid)
end

---@param remoteName string
---@param depth integer? 1 for shallow, nil for full history
---@param progress (fun(info: ffi.ptr<git_indexer_progress>): boolean?)?
---@return true?, string?
function RepoMethods:fetch(remoteName, depth, progress)
	local rmt = RemotePtr()
	local code = lib.git_remote_lookup(rmt, self.ptr, remoteName)
	if code ~= 0 then return nil, git_err() end

	local fopts = nil
	local prog_cb = nil
	if depth or progress then
		fopts = FetchOptions()
		lib.git_fetch_options_init(fopts, 1)
		if depth then fopts.depth = depth end
		if progress then
			local cb = assert(progress)
			prog_cb = ffi.cast("int (*)(const git_indexer_progress *, void *)", function(stats, _)
				return (cb(stats) and -1 or 0) --[[@as number]]
			end)
			fopts.callbacks.transfer_progress = prog_cb
		end
	end

	code = lib.git_remote_fetch(rmt[0], nil, fopts, nil)
	lib.git_remote_free(rmt[0])
	if prog_cb then prog_cb:free() end
	if code ~= 0 then return nil, git_err() end

	return true
end

---@param depth integer? 1 for shallow submodule fetch, nil for full history
---@param progress (fun(info: ffi.ptr<git_indexer_progress>): boolean?)?
---@return true?, string?
function RepoMethods:updateSubmodules(depth, progress)
	local opts = SubmoduleUpdateOptions()
	lib.git_submodule_update_options_init(opts, 1)
	if depth then opts.fetch_opts.depth = depth end

	local prog_cb = nil
	if progress then
		local cb = assert(progress)
		prog_cb = ffi.cast("int (*)(const git_indexer_progress *, void *)", function(stats, _)
			return (cb(stats) and -1 or 0) --[[@as number]]
		end)
		opts.fetch_opts.callbacks.transfer_progress = prog_cb
	end

	local sub_err
	local cb = ffi.cast("int (*)(git_submodule*, const char*, void*)", function(sm)
		local code = lib.git_submodule_update(sm, 1, opts)
		if code ~= 0 and not sub_err then sub_err = git_err() end
		return 0
	end)

	local code = lib.git_submodule_foreach(self.ptr, cb, nil)
	cb:free()
	if prog_cb then prog_cb:free() end

	if code ~= 0 then return nil, git_err() end
	if sub_err then return nil, sub_err end
	return true
end

---@param name string
---@return string?, string?
function RepoMethods:remoteUrl(name)
	local rmt = RemotePtr()
	local code = lib.git_remote_lookup(rmt, self.ptr, name)
	if code ~= 0 then return nil, git_err() end

	local url = ffi.string(lib.git_remote_url(rmt[0]))
	lib.git_remote_free(rmt[0])
	return url
end

---@return string?, string?
function RepoMethods:currentBranch()
	local ref = ReferencePtr()
	local code = lib.git_repository_head(ref, self.ptr)
	if code ~= 0 then return nil, git_err() end

	local name = ffi.string(lib.git_reference_shorthand(ref[0]))
	lib.git_reference_free(ref[0])
	return name
end

--- Makes the files those of a commit, and detaches HEAD to it. Fails if that would overwrite changes.
---@param ref string
---@return true?, string?
function RepoMethods:checkout(ref)
	local opts = CheckoutOptions()
	if lib.git_checkout_options_init(opts, 1) ~= 0 then return nil, git_err() end
	opts.checkout_strategy = 1 -- GIT_CHECKOUT_SAFE

	local op = ObjectPtr()
	if lib.git_revparse_single(op, self.ptr, ref) ~= 0 then return nil, git_err() end
	local oid = Oid()
	ffi.copy(oid, lib.git_object_id(op[0]), assert(ffi.sizeof("git_oid")))

	-- The files first: once HEAD is there, libgit2 takes the old files for changes of the user and keeps them.
	local code = lib.git_checkout_tree(self.ptr, op[0], opts)
	lib.git_object_free(op[0])
	if code == 0 then code = lib.git_repository_set_head_detached(self.ptr, oid) end
	if code ~= 0 then return nil, git_err() end
	return true
end

---@return true?, string?
function RepoMethods:pull()
	local ok, err = self:fetch("origin")
	if not ok then return nil, err end

	local op = ObjectPtr()
	local code = lib.git_revparse_single(op, self.ptr, "FETCH_HEAD")
	if code ~= 0 then return nil, git_err() end

	code = lib.git_reset(self.ptr, op[0], 3, nil) -- GIT_RESET_HARD
	lib.git_object_free(op[0])
	if code ~= 0 then return nil, git_err() end

	return true
end

function RepoMethods:free()
	if self.ptr ~= nil then
		lib.git_repository_free(self.ptr)
		self.ptr = nil
	end
end

-- module

---@class git2
local git2 = {}

---@param path string
---@return git2.Repo?, string?
function git2.open(path)
	local rp = RepositoryPtr()
	local code = lib.git_repository_open(rp, path)
	if code ~= 0 then return nil, git_err() end
	return Repo(rp[0])
end

--- Finds the repository that encloses `startPath` by walking up its parent
--- directories. Unlike open, which needs the exact repository or workdir path, this locates a repository from any directory
--- inside its worktree like a package nested in a monorepo.
---@param startPath string
---@param acrossFs boolean? # keep searching past filesystem boundaries (default false)
---@param ceilingDirs string? # path-list (":" on unix, ";" on Windows) of directories the search must not go above
---@return string? repoPath # absolute path to the repository's git directory
---@return string? err
function git2.discover(startPath, acrossFs, ceilingDirs)
	local buf = Buf()
	local code = lib.git_repository_discover(buf, startPath, acrossFs and 1 or 0, ceilingDirs)
	if code ~= 0 then return nil, git_err() end

	local repoPath = ffi.string(assert(buf.ptr))
	lib.git_buf_dispose(buf)
	return repoPath
end

---@param path string
---@param bare boolean?
---@return git2.Repo?, string?
function git2.init(path, bare)
	local rp = RepositoryPtr()
	local code = lib.git_repository_init(rp, path, bare and 1 or 0)
	if code ~= 0 then return nil, git_err() end
	return Repo(rp[0])
end

---@param url string
---@param path string
---@param branch string?
---@param depth integer? 1 for shallow clone, nil for full history
---@param progress (fun(info: ffi.ptr<git_indexer_progress>): boolean?)?
---@return git2.Repo?, string?
function git2.clone(url, path, branch, depth, progress)
	local rp = RepositoryPtr()
	local opts = nil
	local prog_cb = nil

	if branch or depth or progress then
		local o = CloneOptions()
		lib.git_clone_options_init(o, 1)
		if branch then o.checkout_branch = branch end
		if depth then o.fetch_opts.depth = depth end
		if progress then
			local cb = assert(progress)
			prog_cb = ffi.cast("int (*)(const git_indexer_progress *, void *)", function(stats, _)
				return (cb(stats) and -1 or 0) --[[@as number]]
			end)
			o.fetch_opts.callbacks.transfer_progress = prog_cb
		end
		opts = o
	end

	local code = lib.git_clone(rp, url, path, opts)
	if prog_cb then prog_cb:free() end
	if code ~= 0 then return nil, git_err() end
	return Repo(rp[0])
end

---@param url string
---@param ref string? optional ref name to look up (e.g. "HEAD", "refs/heads/main")
---@return string|table<string, string>|nil, string?
function git2.lsRemote(url, ref)
	local rmt = RemotePtr()
	local code = lib.git_remote_create_detached(rmt, url)
	if code ~= 0 then return nil, git_err() end

	code = lib.git_remote_connect(rmt[0], 0, nil, nil, nil) -- GIT_DIRECTION_FETCH
	if code ~= 0 then
		lib.git_remote_free(rmt[0])
		return nil, git_err()
	end

	local slot = ffi.new("void*[1]")
	local size = ffi.new("size_t[1]")
	code = lib.git_remote_ls(slot, size, rmt[0])
	if code ~= 0 then
		lib.git_remote_disconnect(rmt[0])
		lib.git_remote_free(rmt[0])
		return nil, git_err()
	end

	local heads = ffi.cast("git_remote_head**", slot[0])
	local n = tonumber(size[0])

	if ref then
		for i = 0, n - 1 do
			local head = heads[i]
			if head ~= nil then
				local name = ffi.string(assert(head.name))
				if name == ref then
					local sha = oidStr(head.oid)
					lib.git_remote_disconnect(rmt[0])
					lib.git_remote_free(rmt[0])
					return sha
				end
			end
		end
		lib.git_remote_disconnect(rmt[0])
		lib.git_remote_free(rmt[0])
		return nil, "ref not found: " .. ref
	end

	local result = {}
	for i = 0, n - 1 do
		local head = heads[i]
		if head ~= nil then
			local name = ffi.string(assert(head.name))
			local sha = oidStr(head.oid)
			result[name] = sha
		end
	end

	lib.git_remote_disconnect(rmt[0])
	lib.git_remote_free(rmt[0])
	return result
end

---@return string
function git2.version()
	local major = IntPtr()
	local minor = IntPtr()
	local rev   = IntPtr()
	lib.git_libgit2_version(major, minor, rev)
	return major[0] .. "." .. minor[0] .. "." .. rev[0]
end

git2._gc = ffi.gc(ffi.new("char[1]"), function()
	state.alive = false
	lib.git_libgit2_shutdown()
end)

return git2
