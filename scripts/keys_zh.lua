-- keys_zh.lua — 快捷鍵中英對照表（顯示在 uosc 選單裡）
-- 讀取 mpv 目前「實際生效」的快捷鍵（input-bindings），把每個指令翻成中文，
-- 依類別分組後交給 uosc 的 open-menu 顯示。英文原指令保留在每行後面。
-- 開啟：F1，或 uosc 右鍵選單「工具 > 快捷鍵中英對照」
-- 指令：script-binding keys_zh/open

local mp = require 'mp'
local utils = require 'mp.utils'

local CATS = {
	{id = 'play', title = '播放控制 Playback'},
	{id = 'seek', title = '跳轉 Seeking'},
	{id = 'list', title = '播放清單／章節 Playlist & Chapters'},
	{id = 'audio', title = '音量／音訊 Audio'},
	{id = 'sub', title = '字幕 Subtitles'},
	{id = 'video', title = '畫面調整 Video'},
	{id = 'zoom', title = '縮放／平移／旋轉 Zoom & Pan'},
	{id = 'window', title = '視窗 Window'},
	{id = 'shot', title = '截圖 Screenshot'},
	{id = 'tools', title = '資訊／選單 Info & Menus'},
	{id = 'other', title = '其他 Other'},
}

local function norm(s)
	s = s:gsub('%s+', ' ')
	return (s:gsub('^ ', ''):gsub(' $', ''))
end

-- 完整指令 → {中文, 類別}
local T = {
	['cycle pause'] = {'播放／暫停', 'play'},
	['set pause yes'] = {'暫停', 'play'},
	['set pause no'] = {'播放', 'play'},
	['frame-step'] = {'下一格（逐格播放）', 'play'},
	['frame-back-step'] = {'上一格（逐格倒退）', 'play'},
	['ab-loop'] = {'A-B 區段重複（設 A → 設 B → 取消）', 'play'},
	['cycle-values loop-file inf no'] = {'單檔重複播放 開／關', 'play'},
	['set speed 1'] = {'播放速度恢復正常（1 倍）', 'play'},
	['quit'] = {'結束 mpv', 'play'},
	['quit 4'] = {'結束 mpv（強制中斷）', 'play'},
	['quit-watch-later'] = {'結束並記住播放位置（下次從這裡繼續）', 'play'},

	['revert-seek'] = {'回到上次跳轉前的位置', 'seek'},
	['revert-seek mark'] = {'標記目前位置（之後可用「回到跳轉前位置」跳回）', 'seek'},

	['playlist-next'] = {'下一個檔案', 'list'},
	['playlist-prev'] = {'上一個檔案', 'list'},
	['set playlist-pos 0'] = {'跳到清單第一個檔案', 'list'},
	['set playlist-pos-1 ${playlist-count}'] = {'跳到清單最後一個檔案', 'list'},
	['show-text ${playlist}'] = {'顯示播放清單（文字）', 'list'},
	['cycle edition'] = {'切換版本（Edition）', 'list'},
	['update-clipboard text; loadfile ${clipboard/text} append-play; show-text \'+ ${clipboard/text}\''] =
		{'把剪貼簿裡的路徑／網址加入播放清單', 'list'},
	['set file-local-options/start ${=time-pos}; playlist-play-index current yes; show-text "Reloading current file..."'] =
		{'重新載入目前檔案（保留播放位置）', 'list'},

	['cycle mute'] = {'靜音 開／關', 'audio'},
	['cycle audio'] = {'切換音軌', 'audio'},

	['cycle sub'] = {'切換字幕', 'sub'},
	['cycle sub down'] = {'反向切換字幕', 'sub'},
	['cycle sub-visibility'] = {'顯示／隱藏字幕', 'sub'},
	['cycle secondary-sub-visibility'] = {'顯示／隱藏副字幕', 'sub'},
	['sub-step -1'] = {'字幕時間對齊到上一句（調整字幕同步）', 'sub'},
	['sub-step 1'] = {'字幕時間對齊到下一句（調整字幕同步）', 'sub'},
	['sub-seek -1'] = {'跳到上一句字幕', 'sub'},
	['sub-seek 1'] = {'跳到下一句字幕', 'sub'},
	['cycle-values sub-ass-override "force" "scale"'] = {'切換 ASS 字幕樣式覆寫（強制／縮放）', 'sub'},
	['cycle sub-ass-use-video-data'] = {'切換 ASS 字幕是否依影片長寬比調整', 'sub'},

	['cycle video'] = {'切換影像軌', 'video'},
	['cycle deband'] = {'去色帶（Deband）開／關', 'video'},
	['cycle deinterlace'] = {'反交錯（Deinterlace）開／關', 'video'},
	['cycle-values hwdec no auto'] = {'硬體解碼 開／關', 'video'},
	['cycle-values video-aspect-override "16:9" "4:3" "2.35:1" "no"'] = {'切換長寬比（16:9 → 4:3 → 2.35:1 → 原始）', 'video'},

	['set video-rotate 0'] = {'取消旋轉', 'zoom'},
	['set video-scale-x 1.00; set video-scale-y 1; set video-zoom 0'] = {'縮放與拉伸全部還原', 'zoom'},
	['set video-pan-x 0.00; set video-pan-y 0.00'] = {'平移位置歸零', 'zoom'},
	['set video-align-x 0.00; set video-align-y 0.00'] = {'對齊位置歸零（置中）', 'zoom'},
	['set video-zoom 0; no-osd set panscan 0; no-osd set video-pan-x 0; no-osd set video-pan-y 0; no-osd set video-align-x 0; no-osd set video-align-y 0'] =
		{'縮放、裁切、平移、對齊全部還原', 'zoom'},
	['script-binding positioning/drag-to-pan'] = {'拖曳以平移畫面', 'zoom'},

	['cycle fullscreen'] = {'全螢幕 開／關', 'window'},
	['set fullscreen no'] = {'離開全螢幕', 'window'},
	['cycle ontop'] = {'視窗置頂 開／關', 'window'},

	['screenshot'] = {'截圖（含字幕）', 'shot'},
	['screenshot video'] = {'截圖（不含字幕）', 'shot'},
	['screenshot window'] = {'截圖（整個視窗，含介面與縮放）', 'shot'},
	['screenshot each-frame'] = {'每一格自動截圖 開／關', 'shot'},

	['show-progress'] = {'顯示播放進度與時間', 'tools'},
	['show-text ${track-list}'] = {'顯示所有軌道（文字）', 'tools'},
	['cycle-values osd-level 3 1'] = {'常駐顯示時間 開／關', 'tools'},
	['script-binding stats/display-stats'] = {'顯示影片資訊（數秒後消失）', 'tools'},
	['script-binding stats/display-stats-toggle'] = {'顯示／隱藏影片資訊', 'tools'},
	['script-binding stats/display-page-4-toggle'] = {'mpv 原生快捷鍵清單（英文）', 'tools'},
	['script-binding commands/open'] = {'開啟指令主控台', 'tools'},
	['script-binding osc/visibility'] = {'切換 mpv 原生控制列', 'tools'},
	['discnav menu'] = {'DVD／藍光選單', 'tools'},
	['discnav popup'] = {'DVD／藍光彈出選單', 'tools'},
	['script-binding uosc/menu'] = {'開啟 uosc 右鍵選單', 'tools'},
	['script-binding uosc/keybinds'] = {'uosc 原版快捷鍵清單（英文）', 'tools'},
	['script-binding keys_zh/open'] = {'開啟這份快捷鍵中英對照表', 'tools'},
}

local SELECT = {
	['menu'] = {'mpv 內建選單', 'tools'},
	['context-menu'] = {'mpv 內建右鍵選單', 'tools'},
	['select-aid'] = {'選擇音軌', 'audio'},
	['select-audio-device'] = {'選擇音訊輸出裝置', 'audio'},
	['select-sid'] = {'選擇字幕', 'sub'},
	['select-secondary-sid'] = {'選擇副字幕', 'sub'},
	['select-subtitle-line'] = {'從字幕清單選一句並跳過去', 'sub'},
	['select-secondary-subtitle-line'] = {'從副字幕清單選一句並跳過去', 'sub'},
	['select-vid'] = {'選擇影像軌', 'video'},
	['select-track'] = {'選擇任意軌道', 'tools'},
	['select-chapter'] = {'選擇章節', 'list'},
	['select-edition'] = {'選擇版本（Edition）', 'list'},
	['select-playlist'] = {'從播放清單選擇檔案', 'list'},
	['select-watch-history'] = {'觀看紀錄', 'list'},
	['select-watch-later'] = {'「稍後繼續看」紀錄', 'list'},
	['select-binding'] = {'搜尋並執行快捷鍵（mpv 原生，英文）', 'tools'},
	['show-properties'] = {'檢視所有屬性', 'tools'},
}

local UOSC = {
	['subtitles'] = {'字幕選單', 'sub'}, ['audio'] = {'音軌選單', 'audio'},
	['audio-device'] = {'音訊裝置選單', 'audio'}, ['items'] = {'播放清單選單', 'list'},
	['playlist'] = {'播放清單選單', 'list'}, ['chapters'] = {'章節選單', 'list'},
	['editions'] = {'版本選單', 'list'}, ['stream-quality'] = {'串流畫質選單', 'video'},
	['next'] = {'下一個（清單或資料夾）', 'list'}, ['prev'] = {'上一個（清單或資料夾）', 'list'},
	['open-file'] = {'開啟檔案', 'list'}, ['show-in-directory'] = {'開啟所在資料夾', 'tools'},
	['open-config-directory'] = {'開啟設定檔資料夾', 'tools'}, ['update'] = {'更新 uosc', 'tools'},
	['toggle-ui'] = {'顯示／隱藏 uosc 介面', 'tools'}, ['flash-ui'] = {'短暫顯示 uosc 介面', 'tools'},
	['delete-file-next'] = {'刪除檔案並播放下一個', 'list'},
	['delete-file-prev'] = {'刪除檔案並播放上一個', 'list'},
	['delete-file-quit'] = {'刪除檔案並結束', 'list'},
}

local function strip_sign(s) return (s:gsub('^[+-]', '')) end

local function seconds(a)
	local n = tonumber(a)
	if n and n >= 60 and n % 60 == 0 then return (n / 60) .. ' 分鐘' end
	return a .. ' 秒'
end

-- add <屬性> <數值>
local ADD = {
	['volume'] = function(n, a) return (n >= 0 and '音量調大 ' or '音量調小 ') .. a, 'audio' end,
	['audio-delay'] = function(n, a) return (n >= 0 and '音訊延後 ' or '音訊提前 ') .. a .. ' 秒（調整音畫同步）', 'audio' end,
	['sub-delay'] = function(n, a) return (n >= 0 and '字幕延後 ' or '字幕提前 ') .. a .. ' 秒（調整字幕同步）', 'sub' end,
	['sub-pos'] = function(n) return n >= 0 and '字幕往下移' or '字幕往上移', 'sub' end,
	['sub-scale'] = function(n, a) return (n >= 0 and '字幕放大 ' or '字幕縮小 ') .. a, 'sub' end,
	['chapter'] = function(n) return n >= 0 and '下一章' or '上一章', 'list' end,
	['speed'] = function(n, a) return (n >= 0 and '播放速度加 ' or '播放速度減 ') .. a, 'play' end,
	['contrast'] = function(n, a) return '對比 ' .. (n >= 0 and '+' or '−') .. a, 'video' end,
	['brightness'] = function(n, a) return '亮度 ' .. (n >= 0 and '+' or '−') .. a, 'video' end,
	['gamma'] = function(n, a) return 'Gamma ' .. (n >= 0 and '+' or '−') .. a, 'video' end,
	['saturation'] = function(n, a) return '飽和度 ' .. (n >= 0 and '+' or '−') .. a, 'video' end,
	['hue'] = function(n, a) return '色相 ' .. (n >= 0 and '+' or '−') .. a, 'video' end,
	['video-zoom'] = function(n, a) return (n >= 0 and '畫面放大 ' or '畫面縮小 ') .. a, 'zoom' end,
	['video-pan-x'] = function(n, a) return (n >= 0 and '畫面往右移 ' or '畫面往左移 ') .. a, 'zoom' end,
	['video-pan-y'] = function(n, a) return (n >= 0 and '畫面往下移 ' or '畫面往上移 ') .. a, 'zoom' end,
	['video-align-x'] = function(n, a) return (n >= 0 and '畫面靠右對齊 ' or '畫面靠左對齊 ') .. a, 'zoom' end,
	['video-align-y'] = function(n, a) return (n >= 0 and '畫面靠下對齊 ' or '畫面靠上對齊 ') .. a, 'zoom' end,
	['video-scale-x'] = function(n, a) return (n >= 0 and '畫面水平拉寬 ' or '畫面水平壓窄 ') .. a, 'zoom' end,
	['video-scale-y'] = function(n, a) return (n >= 0 and '畫面垂直拉高 ' or '畫面垂直壓扁 ') .. a, 'zoom' end,
	['panscan'] = function(n) return n >= 0 and '裁切黑邊、放大填滿畫面' or '減少裁切', 'zoom' end,
	['video-rotate'] = function(n, a) return (n >= 0 and '順時針旋轉 ' or '逆時針旋轉 ') .. a .. '°', 'zoom' end,
}

local translate

local function translate_one(cmd)
	if T[cmd] then return T[cmd][1], T[cmd][2] end

	-- 去掉不影響意義的前綴（no-osd = 不顯示提示，repeatable = 按住連發）
	local prefix_note = ''
	local base = cmd
	while true do
		local p, rest = base:match('^(%S+) (.+)$')
		if p == 'no-osd' or p == 'repeatable' or p == 'async' or p == 'osd-auto' or p == 'osd-msg' then
			base = rest
		else
			break
		end
	end
	if base ~= cmd and T[base] then return T[base][1], T[base][2] end

	local a, n, rest

	a = base:match('^seek ([+-]?[%d%.]+) absolute$')
	if a then
		if tonumber(a) == 0 then return '跳到開頭', 'seek' end
		return '跳到 ' .. a .. ' 秒處', 'seek'
	end

	local s, mode = base:match('^seek ([+-]?[%d%.]+)%s*(%a*)$')
	if s then
		n = tonumber(s) or 0
		local word = n >= 0 and '快轉 ' or '倒轉 '
		if mode == 'exact' then word = '精確' .. word end
		return word .. seconds(strip_sign(s)), 'seek'
	end

	local prop, v = base:match('^add ([%w%-]+) ([+-]?[%d%.]+)$')
	if prop and ADD[prop] then
		return ADD[prop](tonumber(v) or 0, strip_sign(v))
	end

	v = base:match('^multiply speed (.+)$')
	if v then
		if v:match('^1/') then return '播放速度變慢（÷' .. v:sub(3) .. '）', 'play' end
		n = tonumber(v) or 1
		if n == 2 then return '播放速度加倍', 'play' end
		if n == 0.5 then return '播放速度減半', 'play' end
		return (n > 1 and '播放速度變快（×' or '播放速度變慢（×') .. v .. '）', 'play'
	end

	v = base:match('^set speed ([%d%.]+)$')
	if v then return '播放速度設為 ' .. v .. ' 倍', 'play' end

	v = base:match('^set window%-scale ([%d%.]+)$')
	if v then return '視窗大小 ' .. math.floor((tonumber(v) or 1) * 100 + 0.5) .. '%', 'window' end

	v = base:match('^script%-binding select/(.+)$')
	if v and SELECT[v] then return SELECT[v][1], SELECT[v][2] end

	v = base:match('^script%-binding uosc/(.+)$')
	if v then
		if UOSC[v] then return 'uosc：' .. UOSC[v][1], UOSC[v][2] end
		return 'uosc：' .. v, 'tools'
	end

	v = base:match('^script%-binding positioning/cursor%-centric%-zoom ([+-]?[%d%.]+)$')
	if v then
		return ((tonumber(v) or 0) >= 0 and '以游標為中心放大 ' or '以游標為中心縮小 ') .. strip_sign(v), 'zoom'
	end

	-- 多個指令以 ; 串接：逐一翻譯
	if base:find(';', 1, true) then
		local parts, cat = {}, nil
		for piece in base:gmatch('[^;]+') do
			local zh, c = translate(norm(piece))
			if not zh then return nil end
			parts[#parts + 1] = zh
			cat = cat or c
		end
		return table.concat(parts, '；'), cat
	end

	prop = base:match('^cycle ([%w%-/]+)$')
	if prop then return '切換 ' .. prop, 'other' end

	return nil
end

translate = translate_one

-- 按鍵名稱顯示
local KEYN = {
	SPACE = '空白鍵', LEFT = '←', RIGHT = '→', UP = '↑', DOWN = '↓',
	ENTER = 'Enter', ESC = 'Esc', BS = 'Backspace', DEL = 'Delete', INS = 'Insert',
	PGUP = 'PageUp', PGDWN = 'PageDown', HOME = 'Home', END = 'End', TAB = 'Tab', SHARP = '#',
	WHEEL_UP = '滾輪↑', WHEEL_DOWN = '滾輪↓', WHEEL_LEFT = '滾輪←', WHEEL_RIGHT = '滾輪→',
	MBTN_LEFT = '滑鼠左鍵', MBTN_RIGHT = '滑鼠右鍵', MBTN_MID = '滑鼠中鍵', MBTN_LEFT_DBL = '左鍵雙擊',
	MBTN_BACK = '滑鼠側鍵（後）', MBTN_FORWARD = '滑鼠側鍵（前）',
	KP_ADD = '數字鍵盤 +', KP_SUBTRACT = '數字鍵盤 −', KP_MULTIPLY = '數字鍵盤 *', KP_DIVIDE = '數字鍵盤 /',
	KP_ENTER = '數字鍵盤 Enter', KP_DEC = '數字鍵盤 .',
	KP_BEGIN = '數字鍵盤 5（NumLock 關）', KP_UP = '數字鍵盤 8（NumLock 關）', KP_DOWN = '數字鍵盤 2（NumLock 關）',
	KP_LEFT = '數字鍵盤 4（NumLock 關）', KP_RIGHT = '數字鍵盤 6（NumLock 關）', KP_HOME = '數字鍵盤 7（NumLock 關）',
	KP_END = '數字鍵盤 1（NumLock 關）', KP_PGUP = '數字鍵盤 9（NumLock 關）', KP_PGDWN = '數字鍵盤 3（NumLock 關）',
	PLAY = '多媒體鍵 播放', PAUSE = '多媒體鍵 暫停', PLAYPAUSE = '多媒體鍵 播放／暫停',
	PLAYONLY = '多媒體鍵 只播放', PAUSEONLY = '多媒體鍵 只暫停', STOP = '多媒體鍵 停止',
	NEXT = '多媒體鍵 下一首', PREV = '多媒體鍵 上一首', FORWARD = '多媒體鍵 快轉', REWIND = '多媒體鍵 倒轉',
	MUTE = '多媒體鍵 靜音', VOLUME_UP = '多媒體鍵 音量+', VOLUME_DOWN = '多媒體鍵 音量−',
	POWER = '電源鍵', MENU = '選單鍵', CLOSE_WIN = '視窗關閉鈕 ✕', ZOOMIN = '觸控板放大', ZOOMOUT = '觸控板縮小',
}

local function human_key(key)
	-- 序列按鍵，例如 g-a = 先按 g 再按 a
	if key:match('^%w%-%w$') then
		return key:sub(1, 1) .. ' 然後 ' .. key:sub(3, 3)
	end
	local mods, last = key:match('^(.*%+)(.+)$')
	if not last or last == '' then mods, last = '', key end
	if key:sub(-1) == '+' and key:sub(-2, -2) == '+' then mods, last = key:sub(1, -2), '+' end
	local name = KEYN[last] or (last:match('^KP(%d)$') and ('數字鍵盤 ' .. last:sub(3)))
	if not name then
		if #last == 1 and last:match('%u') then
			name = 'Shift+' .. last
		else
			name = last
		end
	end
	return (mods or '') .. name
end

local SKIP_KEY = {MOUSE_MOVE = true, MOUSE_ENTER = true, MOUSE_LEAVE = true, UNMAPPED = true, ANY_UNICODE = true}

-- 一般鍵盤按鍵排前面；數字鍵盤／滑鼠其次；多媒體鍵、電源鍵等最後
local function key_rank(k)
	local last = k:match('([^+]+)$') or k
	local name = KEYN[last] or ''
	if name:match('^多媒體鍵') or last == 'POWER' or last == 'CLOSE_WIN' or last:match('^ZOOM') or last == 'MENU' then
		return 100 + #k
	end
	if k:match('KP') or k:match('MBTN') or k:match('WHEEL') then return 50 + #k end
	return #k
end

local function short(s, max)
	if #s <= max then return s end
	-- 以 UTF-8 安全方式截斷（指令幾乎都是 ASCII）
	return s:sub(1, max) .. '…'
end

local function build_menu()
	local active = {}
	for _, b in ipairs(mp.get_property_native('input-bindings', {})) do
		if b.owner ~= 'uosc' and (b.priority or 0) >= 0 and not SKIP_KEY[b.key] then
			local cur = active[b.key]
			local bw, cw = b.is_weak or false, cur and (cur.is_weak or false)
			if not cur or (cw and not bw) or (bw == cw and b.priority > cur.priority) then
				active[b.key] = b
			end
		end
	end

	local by_cmd, entries = {}, {}
	for key, b in pairs(active) do
		local cmd = norm(b.cmd or '')
		if cmd ~= '' and cmd ~= 'ignore' then
			local e = by_cmd[cmd]
			if not e then
				e = {cmd = cmd, keys = {}}
				by_cmd[cmd] = e
				entries[#entries + 1] = e
			end
			e.keys[#e.keys + 1] = key
		end
	end

	local groups = {}
	for _, c in ipairs(CATS) do groups[c.id] = {} end

	for _, e in ipairs(entries) do
		table.sort(e.keys, function(x, y)
			local rx, ry = key_rank(x), key_rank(y)
			if rx ~= ry then return rx < ry end
			return x < y
		end)
		local hk = {}
		for i, k in ipairs(e.keys) do
			if i > 3 then
				hk[#hk + 1] = '…'
				break
			end
			hk[#hk + 1] = human_key(k)
		end
		local zh, cat = translate(e.cmd)
		if not zh then zh, cat = '（未翻譯）', 'other' end
		local list = groups[cat] or groups.other
		list[#list + 1] = {
			title = zh .. '　｜　' .. short(e.cmd, 48),
			hint = table.concat(hk, ', '),
			value = e.cmd,
			sort_key = zh,
		}
	end

	local root = {}
	for _, c in ipairs(CATS) do
		local items = groups[c.id]
		if #items > 0 then
			table.sort(items, function(x, y) return x.sort_key < y.sort_key end)
			for _, it in ipairs(items) do it.sort_key = nil end
			root[#root + 1] = {id = 'cat-' .. c.id, title = c.title, hint = tostring(#items), items = items}
		end
	end

	return {
		type = 'keys-zh',
		title = '快捷鍵 中英對照 Key bindings',
		items = root,
		search_style = 'palette',
		search_submenus = true,
		footnote = '點一下即可執行該指令；直接打字可搜尋中文或英文',
	}
end

-- category: 可省略；給類別 id（play, seek, list, audio, sub, video, zoom, window, shot, tools, other）
-- 會直接打開該類別，例如 input.conf 寫：  F2  script-message-to keys_zh open sub
local function open(category)
	local args = {'script-message-to', 'uosc', 'open-menu', utils.format_json(build_menu())}
	if category and category ~= '' then args[#args + 1] = 'cat-' .. category end
	local unpack_args = table.unpack or unpack -- mpv 用 LuaJIT（5.1），沒有 table.unpack
	mp.commandv(unpack_args(args))
end

mp.add_key_binding(nil, 'open', function() open() end)
mp.register_script_message('open', open)

-- 除錯用：把翻譯結果寫到檔案，方便檢查有沒有漏翻
mp.register_script_message('dump', function(path)
	local m = build_menu()
	local lines = {}
	for _, g in ipairs(m.items) do
		lines[#lines + 1] = '## ' .. g.title
		for _, it in ipairs(g.items) do lines[#lines + 1] = it.hint .. '\t' .. it.title end
	end
	local f = io.open(path, 'w')
	if f then
		f:write(table.concat(lines, '\n'))
		f:close()
	end
end)
