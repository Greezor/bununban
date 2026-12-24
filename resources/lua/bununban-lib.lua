function is_nil(v) return type(v) == "nil" end
function is_boolean(v) return type(v) == "boolean" end
function is_number(v) return type(v) == "number" end
function is_string(v) return type(v) == "string" end
function is_table(v) return type(v) == "table" end
function is_function(v) return type(v) == "function" end
function is_thread(v) return type(v) == "thread" end
function is_userdata(v) return type(v) == "userdata" end



function uuid()
    local template ='xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'
    return string.gsub(template, '[xy]', function (c)
        local v = (c == 'x') and math.random(0, 0xf) or math.random(8, 0xb)
        return string.format('%x', v)
    end)
end



function execf(fname, desync)
    _G.desync = desync
    local ok, ret = pcall(_G[fname])
    _G.desync = nil

    if not ok then
        error(ret)
    end

    return ret
end



function loadf(fname, src)
    if not _G[fname] then
        local fn, err = load(src, fname)

        if not fn then
            error(err)
        end

        _G[fname] = fn
    end
end



function arange(start, stop, step)
    local a = {start}
    step = step or 1

    while start < stop do
        start = start + step
        table.insert(a, start)
    end

    return a
end



function array(...)
    return {...}
end



function map(...)
    local m = {}

    local n = select("#", ...)
    for i = 1, n, 2 do
        local key = select(i, ...)
        local val = select(i + 1, ...)

        m[key] = val
    end

    return m
end



function len(v)
    return #v
end



function clamp(val, min, max)
    return math.max(min, math.min(max, val))
end



function array_mixed_search(a, f, v)
    local field_valid = f and f ~= ""

    if type(v) == "function" then
        for i, item in ipairs(a) do
            if ( field_valid and v(item[f]) ) or ( not field_valid and v(item) ) then
                return i
            end
        end

        return nil
    end

    if not field_valid then
        return array_search(a, v)
    end

    return array_field_search(a, f, v)
end



function get_by_path(desync, target, path)
    local value = target
    local parent = nil
    local key = nil

    for k in string.gmatch(path, "[^.]+") do
        if value == nil then
            return nil, nil, nil
        end

        parent = value
        key = k

        local search_key, search_val = string.match(key, "^%[(.-)=(.+)%]$")
        if search_key and search_val then
            local numval = string.match(search_val, "^(%-?%d+)$")
            local strval = string.match(search_val, "^['\"](.+)['\"]$")

            if numval then
                search_val = tonumber(numval)
            elseif strval then
                search_val = strval
            elseif search_val == "nil" then
                search_val = nil
            else
                search_val = desync[search_val] or _G[search_val]
            end

            key = array_mixed_search(value, search_key, search_val)
        else
            local numkey = string.match(key, "^%[(%-?%d+)%]$")
            local strkey = string.match(key, "^%[['\"](.+)['\"]%]$")
            local varkey = string.match(key, "^%[(.+)%]$")

            if numkey or key == "[]" then
                numkey = tonumber(numkey or 0)

                if numkey < 1 then
                    numkey = #value + numkey + 1
                end

                key = numkey
            elseif strkey then
                key = strkey
            elseif varkey then
                key = desync[varkey] or _G[varkey]

                if type(key) == "function" then
                    key = array_mixed_search(value, "", key) or key
                end
            end
        end

        value = value[key]
    end

    return value, parent, key
end



function delayed(fn, ms, data)
    local id = uuid()

    local function del()
        _G[id] = nil
    end

    _G[id] = function(name, data)
        fn(data)
        del()
    end

    if ms < 10 then
        ms = 10
    end

    timer_set(id, id, ms, true, data)

    return function()
        timer_del(id)
        del()
    end
end



function debounced(fn, ms)
    local id = uuid()

    _G[id] = function(name, data)
        fn(data)
    end

    if ms < 10 then
        ms = 10
    end

    return function(arg)
        timer_set(id, id, ms, true, arg)
    end
end



function shuffle(tbl)
    for i = #tbl, 2, -1 do
        local j = math.random(i)
        tbl[i], tbl[j] = tbl[j], tbl[i]
    end

    return tbl
end



function create_shuffled_bag(arr, reset_index)
    local i = 0
    reset_index = reset_index or #arr

    return function()
        if #arr == 0 then
            return nil
        end

        i = i + 1

        if i > reset_index then
            i = 1
        end

        if i == 1 then
            shuffle(arr)
        end

        return arr[i]
    end
end



function create_circular_iterator(arr)
    local i = 0

    return function(current)
        if #arr == 0 then
            return nil
        end

        if current then
            local key = array_search(arr, current)
            if key then i = key end
        end

        i = i + 1

        if i > #arr then
            i = 1
        end

        return arr[i]
    end
end



rndword = create_shuffled_bag({
    "amber", "aqua", "azure", "beige", "black", "blue", "bronze", "brown", "cobalt", 
    "copper", "coral", "crimson", "cyan", "emerald", "gold", "gray", "green", "indigo", 
    "ivory", "jade", "magenta", "maroon", "mustard", "neon", "olive", "orange", "peach", 
    "pink", "platinum", "purple", "red", "ruby", "rust", "sapphire", "silver", "teal", 
    "violet", "white", "yellow",
    
    "alpaca", "ant", "ape", "badger", "bat", "bear", "bee", "bird", "bison", "bug", 
    "camel", "cat", "cobra", "crab", "crane", "crow", "deer", "dingo", "dog", "dolphin", 
    "dove", "dragon", "duck", "eagle", "elk", "falcon", "fish", "fly", "fox", "frog", 
    "gecko", "goat", "goose", "gorilla", "gull", "hawk", "horse", "hound", "husky", 
    "iguana", "impala", "jaguar", "koala", "kraken", "lemur", "leopard", "lion", "lizard", 
    "llama", "lynx", "mantis", "monkey", "moose", "mouse", "mule", "newt", "orca", 
    "ostrich", "otter", "owl", "panda", "panther", "parrot", "pelican", "penguin", "pig", 
    "pigeon", "pony", "pug", "puma", "rabbit", "rat", "raven", "rhino", "robin", "salmon", 
    "seal", "shark", "sheep", "skunk", "snail", "snake", "spider", "squid", "swan", 
    "tiger", "toad", "turtle", "viper", "wasp", "whale", "wolf", "wombat", "worm", "yak", 
    "zebra",
    
    "abyss", "air", "ash", "asteroid", "aura", "aurora", "autumn", "canyon", "cave", 
    "cliff", "comet", "cosmic", "cosmos", "crater", "creek", "dawn", "day", "desert", 
    "dew", "dust", "earth", "eclipse", "ember", "fire", "flame", "flora", "forest", 
    "frost", "galaxy", "glacier", "globe", "horizon", "ice", "island", "jungle", "lake", 
    "lava", "leaf", "lunar", "magma", "marsh", "meteor", "mist", "moon", "moss", 
    "mountain", "nebula", "night", "nova", "ocean", "orbit", "peak", "pebble", "planet", 
    "plasma", "pond", "pulsar", "rain", "reef", "river", "rock", "root", "sand", "sea", 
    "shadow", "sky", "snow", "solar", "spark", "spring", "star", "stone", "storm", 
    "stream", "summer", "sun", "surf", "swamp", "terra", "thunder", "tide", "timber", 
    "tree", "tundra", "twilight", "valley", "vapor", "vortex", "water", "wave", "wind", 
    "winter", "wood",
    
    "alert", "alive", "atomic", "awake", "basic", "better", "big", "bitter", "blind", 
    "bold", "brave", "brief", "bright", "broad", "broken", "calm", "careful", "cheap", 
    "chill", "clean", "clear", "clever", "cold", "cool", "crazy", "crisp", "cruel", 
    "dark", "dead", "deep", "direct", "dirty", "dry", "dull", "dusty", "early", "easy", 
    "empty", "epic", "exact", "extra", "fair", "false", "fast", "fine", "firm", "flat", 
    "free", "fresh", "full", "fun", "funny", "gentle", "glad", "good", "grand", "great", 
    "hard", "happy", "heavy", "hidden", "high", "holy", "hot", "huge", "hyper", "icy", 
    "ideal", "inner", "just", "keen", "kind", "large", "late", "lazy", "left", "light", 
    "little", "live", "local", "long", "loose", "loud", "lucky", "mad", "magic", "main", 
    "major", "mega", "minor", "neat", "new", "nice", "noble", "odd", "old", "open", 
    "outer", "pale", "past", "perfect", "plain", "poor", "prime", "proud", "pure", 
    "quick", "quiet", "rare", "raw", "real", "rich", "right", "rough", "round", "royal", 
    "sad", "safe", "salty", "same", "secret", "sharp", "short", "shy", "sick", "silent", 
    "silly", "slick", "slow", "small", "smart", "smooth", "soft", "solid", "sour", 
    "spare", "spicy", "stark", "stern", "stiff", "still", "strict", "strong", "sweet", 
    "swift", "tall", "tame", "tart", "thick", "thin", "tidy", "tiny", "tough", "true", 
    "twin", "ultra", "unique", "urban", "valid", "vast", "warm", "weak", "wet", "wild", 
    "wise", "wrong", "young", "zero",

    "algorithm", "apex", "armor", "avatar", "axis", "beacon", "beta", "block", "bot", 
    "byte", "cache", "cipher", "circuit", "clone", "cloud", "code", "core", "crypto", 
    "cyber", "data", "delta", "echo", "edge", "enigma", "epoch", "ether", "flux", 
    "force", "fractal", "gear", "grid", "hash", "helix", "host", "hub", "icon", "index", 
    "kilo", "laser", "logic", "macro", "matrix", "mesh", "micro", "nano", "nexus", 
    "node", "omega", "optic", "path", "ping", "pixel", "port", "proxy", "pulse", 
    "quantum", "query", "radar", "relay", "retro", "route", "script", "server", "signal", 
    "sonic", "source", "spark", "sphere", "sync", "syntax", "system", "tech", "token", 
    "trace", "track", "vector", "vertex", "virus", "void", "web", "wire", "zone"
})

function genphrase(count, separator)
    count = count or 2
    separator = separator or "-"

    if count <= 0 then return "" end

    local words = {}

    for i = 1, count do
        words[i] = rndword()
    end

    return table.concat(words, separator)
end



rndhost = create_shuffled_bag({
    "google.com",
    "googleapis.com",
    "gstatic.com",
    "microsoft.com",
    "windows.com",
    "xbox.com",
    "playstation.com",
    "steampowered.com",
    "epicgames.com",
    "nintendo.com",
    "twitch.tv",
    "ttvnw.net",
    "github.com",
    "gitlab.com",
    "npmjs.com",
    "docker.com",
    "vercel.app"
})



rndruhost = create_shuffled_bag({
    "ya.ru",
    "yandex.net",
    "yastatic.net",
    "yandex.ru",
    "dzen.ru",
    "mail.ru",
    "vk.ru",
    "userapi.com",
    "vkvideo.ru",
    "sber.ru",
    "cloud.ru",
    "avito.ru",
    "4pda.to",
    "ozon.ru",
    "wildberries.ru"
})



local CACHE_STATE_KEY = {}
local NIL_KEY = {}
local NAN_KEY = {}

local function pack(...)
    return { n = select("#", ...), ... }
end

local function get_nested_cache(cache, ...)
    local nested = cache

    local n = select("#", ...)
    for i = 1, n do
        local arg = select(i, ...)

        if arg == nil then arg = NIL_KEY end
        if arg ~= arg then arg = NAN_KEY end

        if not nested[arg] then nested[arg] = {} end
        nested = nested[arg]
    end

    return nested
end

function memoize(fn, ttl, touch)
    local cache = {}

    local memfn = function(...)
        local nested_cache = get_nested_cache(cache, ...)
        local state = nested_cache[CACHE_STATE_KEY]

        if state == nil then
            local values = pack(fn(...))

            state = {
                values = values,
                unmemoize = debounced(function()
                    nested_cache[CACHE_STATE_KEY] = nil
                end, ttl or 0)
            }

            nested_cache[CACHE_STATE_KEY] = state

            if ttl then
                state.unmemoize()
            end
        elseif ttl and touch then
            state.unmemoize()
        end

        return unpack(state.values, 1, state.values.n)
    end

    local set_ttl = function(newttl)
        ttl = newttl
    end

    local set_touch = function(newtouch)
        touch = newtouch
    end

    return memfn, set_ttl, set_touch
end 



function create_fake_dns(domains, is_tcp, id, flags)
    if type(domains) == "string" then
        domains = { domains }
    end
    
    id = id or "\x00\x00"
    flags = flags or "\x01\x00"

    local header = id .. flags .. bu16(#domains) .. "\x00\x00\x00\x00\x00\x00"

    local body = ""

    for i, domain in ipairs(domains) do
        for part in string.gmatch(domain, "[^.]+") do
            body = body .. bu8(#part) .. part
        end

        body = body .. "\x00\x00\x01\x00\x01"
    end

    local fake = header .. body

    if is_tcp then
        fake = bu16(#fake) .. fake
    end

    return fake
end



function create_sni_ext(...)
    local sni_list = {}
    local sni_ext = { type = TLS_EXT_SERVER_NAME, dis = { list = sni_list } }

    local n = select("#", ...)
    for i = 1, n do
        local arg = select(i, ...)

        if type(arg) == "string" then
            sni_list[#sni_list + 1] = { name = arg, type = 0 }
        end

        if type(arg) == "number" and #sni_list > 0 then
            sni_list[#sni_list].type = arg
        end
    end

    return sni_ext
end



local greases = { 2570, 6666, 10762, 14858, 18954, 23050, 27146, 31242, 35338, 39434, 43530, 47626, 51722, 55818, 59914, 64010 }

function is_grease(id)
    return array_search(greases, id) ~= nil
end

rnd_grease = create_shuffled_bag(greases)

function gen_quic_tp_grease()
    local b1 = 0xc0 + math.random(0, 63)
    local b2 = math.random(0, 255)
    local b3 = math.random(0, 255)
    local b4 = math.random(0, 255)
    local b5 = math.random(0, 255)
    local b6 = math.random(0, 255)
    local b7 = math.random(0, 255)
    local b8 = math.random(0, 224)

    local rem = (b1 % 64) % 31
    rem = (rem * 8 + b2) % 31
    rem = (rem * 8 + b3) % 31
    rem = (rem * 8 + b4) % 31
    rem = (rem * 8 + b5) % 31
    rem = (rem * 8 + b6) % 31
    rem = (rem * 8 + b7) % 31
    rem = (rem * 8 + b8) % 31

    b8 = b8 + ((27 - rem) % 31)

    return {
        type = string.char(b1, b2, b3, b4, b5, b6, b7, b8),
        data = brandom(math.random(0, 15))
    }
end



function tls_client_hello_mutate(ctx, desync)
    if not direction_check(desync) then return end

    if not desync.arg.ops then
        error("tls_client_hello_mutate: 'ops' arg required")
    end
    
    local tdis = tls_dissect(desync[desync.arg.copy] or _G[desync.arg.copy] or desync.reasm_data or desync.dis.payload)

    if desync.arg.fallback and (not tdis or not tdis.handshake or not tdis.handshake[TLS_HANDSHAKE_TYPE_CLIENT] or not tdis.handshake[TLS_HANDSHAKE_TYPE_CLIENT].dis) then
        tdis = tls_dissect(blob(desync, desync.arg.fallback))
    end

    if not tdis then
        if desync.arg.optional then return end
        error("tls_client_hello_mutate: could not dissect tls")
    end

    for op in string.gmatch(desync.arg.ops, "[%w_]+%(.-%)") do
        local func, args_str = string.match(op, "^([%w_]+)%((.-)%)$")

        local args = {}
        for arg in string.gmatch(args_str, "[^,]+") do
            table.insert(args, arg)
        end

        local value, parent, key = get_by_path(desync, tdis, args[1])
        local available = parent and key

        if func == "get" then

            desync[args[2]] = value

        elseif func == "set" and parent then

            parent[key] = desync[args[2]] or _G[args[2]]

        elseif func == "set_str" and parent then

            parent[key] = args[2]

        elseif func == "set_num" and parent then

            parent[key] = tonumber(args[2])

        elseif func == "set_bool" and parent then

            parent[key] = args[2] == "true"

        elseif func == "set_nil" and parent then

            parent[key] = nil

        elseif func == "try_set" and available then

            local v = desync[args[2]] or _G[args[2]]
            if v then
                parent[key] = v
            end

        elseif func == "rnd" and available then

            if type(value) ~= "string" then
                error("tls_client_hello_mutate: rnd: target must be a string")
            end

            parent[key] = brandom(#value)

        elseif func == "insert" and available then

            local v = desync[args[2]] or _G[args[2]]
            if v then
                table.insert(parent, key, v)
            end

        elseif func == "insert_str" and available then

            table.insert(parent, key, args[2])

        elseif func == "insert_num" and available then

            table.insert(parent, key, tonumber(args[2]))

        elseif func == "insert_bool" and available then

            table.insert(parent, key, args[2] == "true")

        elseif func == "remove" and available then

            while available do
                table.remove(parent, key)
                value, parent, key = get_by_path(desync, tdis, args[1])                
                available = parent and key
            end

        elseif func == "shuffle" and value then

            if type(value) == "table" then
                shuffle(value)
            end

        elseif func == "clear" and value then

            if type(value) == "table" then
                while #value > 0 do
                    value[1] = nil
                end
            end

        end
    end

    if desync.arg.blob then
        local fake = tls_reconstruct(tdis)

        if not fake then
            error("tls_client_hello_mutate: reconstruct error")
        end

        desync[desync.arg.blob] = fake
    end
end



function timeout(ctx, desync)
    if not desync.track then return end

    local state = desync.track.lua_state

    if not state.timeout then
        state.timeout = {}
    end

    local is_rst = bitand(desync.dis.tcp.th_flags, TH_RST) ~= 0
    local is_fin = bitand(desync.dis.tcp.th_flags, TH_FIN) ~= 0

    local mode, pos = string.match(desync.arg.cutoff_after or "", "^([ndbsp])(%d+)$")
    local is_cutoff = mode and pos_get_pos(desync.track.pos.server, mode) > tonumber(pos)

    if state.timeout.cancel and (desync.outgoing or not is_rst) then
        state.timeout.cancel()
    end

    if is_rst or is_fin or is_cutoff then
        instance_cutoff_shim(ctx, desync)
        return
    end

    if not desync.outgoing then return end

    if desync.arg.callback and not state.timeout.callback then
        local fname = desync.func_instance .. "__timeout_callback"
        loadf(fname, desync.arg.callback)
        state.timeout.callback = fname
    end

    if desync.arg.reset then
        local dis = deepcopy(desync.dis)
        dis_reverse(dis)

        dis.payload = nil
        dis.tcp.th_flags = TH_RST
        dis.tcp.th_win = desync.track and desync.track.pos.server.tcp.winsize or 64
        dis.tcp.options = nil

        if dis.ip6 then
            dis.ip6.ip6_flow = desync.track and desync.track.pos.server.ip6_flow or 0x60000000
        end

        if not state.timeout.reset then
            state.timeout.reset = { opts = { ifout = desync.ifin } }
        end

        state.timeout.reset.dis = dis
    end

    state.timeout.cancel = delayed(
        function(data)
            if data.timeout.callback then
                execf(data.timeout.callback, data.desync)
            end

            if data.timeout.reset then
                rawsend_dissect(data.timeout.reset.dis, data.timeout.reset.opts)
            end
        end,
        tonumber(desync.arg.ms) or 3000,
        { desync = desync, timeout = state.timeout }
    )
end



function call(ctx, desync)
    if not desync.arg.fn then
        error("call: 'fn' arg required")
    end

    if desync.arg.args then
        if type(desync.arg.args) ~= "table" then
            error("call: 'args' arg must be a table")
        end

        for arg, value in pairs(desync.arg.args) do
            desync.arg[arg] = value
        end
    end

    return _G[desync.arg.fn](ctx, desync)
end



mem = (
    function()
        local mem_cache, mem_set_ttl, mem_set_touch = memoize(function(memkey) return {} end)

        return function(ctx, desync)
            if not desync.arg.get then
                error("mem: 'get' arg required")
            end

            if not desync.arg.set then
                error("mem: 'set' arg required")
            end

            if desync.arg.ttl then
                mem_set_ttl(tonumber(desync.arg.ttl))
            else
                mem_set_ttl(nil)
            end

            if desync.arg.touch then
                mem_set_touch(true)
            else
                mem_set_touch(false)
            end

            local key = desync.arg.key or host_ip(desync)
            local memkey = key .. "__" .. desync.arg.get
            local memval = mem_cache(memkey)

            local fname = desync.func_instance .. "__mem_set"
            loadf(fname, desync.arg.set)

            if memval.value == nil then
                memval.value = execf(fname, desync)
            end

            desync[desync.arg.get] = memval.value
        end
    end
)()



function drop_rst(ctx, desync)
    if bitand(desync.dis.tcp.th_flags, TH_RST) ~= 0 then
        return VERDICT_DROP
    end

    return VERDICT_PASS
end



function var_print(v)
	local function dbg(v,level)
		if type(v)=="table" then
			for key, value in pairs(v) do
				print(string.rep(" ",2*level).."."..tostring(key))
				dbg(v[key],level+1)
			end
		elseif type(v)=="string" then
			print(string.rep(" ",2*level)..type(v).." "..str_or_hex(v))
		else
			print(string.rep(" ",2*level)..type(v).." "..make_readable(v))
		end
	end
	dbg(v,0)
end



function foreach(ctx, desync)
    if not desync.arg.list then
        error("foreach: missing arg 'list'")
    end

    if not desync.arg.var then
        error("foreach: missing arg 'var'")
    end

    local items = desync[desync.arg.list]
	if not items or type(items) ~= "table" then
		error("repeater: invalid arg 'list'")
	end

	local iff = desync.arg.iff or "cond_true"
	if type(_G[iff]) ~= "function" then
		error("repeater: invalid 'iff' function '"..iff.."'")
	end

    orchestrate(ctx, desync)

	if #desync.plan==0 then
		DLOG("foreach: execution plan is empty")
		return
	end

    local neg = desync.arg.neg
	local stop = desync.arg.stop
	local clear = desync.arg.clear
	local verdict = VERDICT_PASS
	local instances = tonumber(desync.arg.instances) or 1
	local repinst = desync.func_instance

	if instances > #desync.plan then
		instances = #desync.plan
	end

    local plancopy = deepcopy(desync.plan)

    local varname = desync.arg.var
    local keyname = desync.arg.key
    for i, item in ipairs(items) do
        desync[varname] = item

        if keyname then
            desync[keyname] = i
        end

        if not logical_xor(_G[iff](desync), neg) then
			DLOG("foreach: break by iff")
			break
		end

        DLOG("foreach: "..repinst.." "..i.."/"..#items)

        local ct_end = #desync.plan - instances
        repeat
			local instance = plan_instance_pop(desync)
			verdict = plan_instance_execute(desync, verdict, instance)
		until #desync.plan <= ct_end

        desync.plan = deepcopy(plancopy)
    end

    for i = 1, instances do
		table.remove(desync.plan, 1)
	end

    if clear then
		plan_clear(desync)
		return verdict
	elseif stop then
		return verdict
	end

	return verdict_aggregate(verdict, replay_execution_plan(desync))
end
