-- SCRIPT FULL TỔNG HỢP V22 (ĐÃ THAY THẾ HÀM CẤP ĐỘ 40)
if not gg.isVisible() then gg.setVisible(false) end

------------------------------------------------------
-- LOAD DATABASE ONLINE VÀ TẠO GROUPS
------------------------------------------------------
local GROUPS_DB_URL = "https://raw.githubusercontent.com/Hituong/jwtg_trade_database.lua.txt/refs/heads/main/jwtg_trade_database.lua.txt?t=" .. os.time()
local groups = {}
local tradeDB = nil
local groupsLoaded = false

function loadGroupsFromDatabase()
    gg.toast("📥 Đang tải danh sách ID từ database...")
    
    local response = gg.makeRequest(GROUPS_DB_URL)
    if response == nil or response.content == nil then
        gg.alert("❌ Không thể tải database, kiểm tra kết nối Internet.")
        return false
    end

    local size = string.len(response.content)
    if size < 100 then
        gg.alert("❌ File quá nhỏ, kiểm tra URL.")
        return false
    end

    local chunk = load(response.content)
    if chunk == nil then
        gg.alert("❌ Lỗi đọc database.")
        return false
    end

    local data = chunk()
    if data == nil then
        gg.alert("❌ Database không hợp lệ.")
        return false
    end
    
    tradeDB = data
    groups = {}
    
    local function addSpecies(groupName, speciesList)
        if speciesList == nil or #speciesList == 0 then return end
        for _, item in ipairs(speciesList) do
            if type(item) == "table" and #item >= 2 then
                local name = item[1]
                local id = item[2]
                local found = false
                for _, g in ipairs(groups) do
                    if g.name == groupName then
                        table.insert(g.species, {name, id})
                        found = true
                        break
                    end
                end
                if not found then
                    table.insert(groups, {
                        name = groupName,
                        species = {{name, id}}
                    })
                end
            end
        end
    end
    
    -- Khủng long
    if data.dinosaurios and data.dinosaurios.terrestres and data.dinosaurios.terrestres.no_hibridos then
        local nh = data.dinosaurios.terrestres.no_hibridos
        addSpecies("😀 ĂN THỊT", nh.carnivoros)
        addSpecies("😀 ĂN CỎ", nh.herviboros)
        addSpecies("😀 KHỦNG LONG CÁNH", nh.pterosaurios)
        addSpecies("😀 LƯỠNG CƯ", nh.anfibios)
    end
    
    if data.dinosaurios and data.dinosaurios.terrestres and data.dinosaurios.terrestres.hibridos then
        local h = data.dinosaurios.terrestres.hibridos
        addSpecies("😀 LAI TẠO - Ăn thịt", h.carnivoros_h)
        addSpecies("😀 LAI TẠO - Ăn cỏ", h.herviboros_h)
        addSpecies("😀 LAI TẠO - Cánh", h.pterosaurios_h)
        addSpecies("😀 LAI TẠO - Lưỡng cư", h.anfibios_h)
    end
    
    if data.dinosaurios and data.dinosaurios.acuaticos and data.dinosaurios.acuaticos.no_hibridos then
        local nh = data.dinosaurios.acuaticos.no_hibridos
        addSpecies("😀 MẶT NƯỚC", nh.superficie)
        addSpecies("😀 RẠN SAN HÔ", nh.arrecife)
        addSpecies("😀 HANG ĐỘNG", nh.cueva)
    end
    
    if data.dinosaurios and data.dinosaurios.acuaticos and data.dinosaurios.acuaticos.hibridos then
        local h = data.dinosaurios.acuaticos.hibridos
        addSpecies("😀 LAI TẠO - Mặt nước", h.superficie_h)
        addSpecies("😀 LAI TẠO - San hô", h.arrecife_h)
        addSpecies("😀 LAI TẠO - Hang động", h.cueva_h)
    end
    
    if data.dinosaurios and data.dinosaurios.cenozoicos and data.dinosaurios.cenozoicos.no_hibridos then
        local nh = data.dinosaurios.cenozoicos.no_hibridos
        addSpecies("😀 TUYẾT", nh.nieves)
        addSpecies("😀 XA VAN", nh.sabanas)
        addSpecies("😀 HANG ĐỘNG", nh.cavernas)
    end
    
    if data.dinosaurios and data.dinosaurios.cenozoicos and data.dinosaurios.cenozoicos.hibridos then
        local h = data.dinosaurios.cenozoicos.hibridos
        addSpecies("😀 LAI TẠO - Tuyết", h.nieves_h)
        addSpecies("😀 LAI TẠO - Xa van", h.sabanas_h)
        addSpecies("😀 LAI TẠO - Hang động", h.cavernas_h)
    end
    
    if data.dinosaurios and data.dinosaurios.super_hibridos then
        addSpecies("😀 SIÊU LAI TẠO", data.dinosaurios.super_hibridos)
    end
    
    if data.dinosaurios and data.dinosaurios.boss then
        addSpecies("😀 BOSS", data.dinosaurios.boss)
    end

    -- MODS
    if data.mods then
        if data.mods.ataque then addSpecies("⚔️ MODS - Tấn công", data.mods.ataque) end
        if data.mods.defensa then addSpecies("🛡️ MODS - Phòng thủ", data.mods.defensa) end
        if data.mods.soporte then addSpecies("🛠️ MODS - Hỗ trợ", data.mods.soporte) end
        if data.mods.curacion then addSpecies("❤️ MODS - Hồi phục", data.mods.curacion) end
    end
    
    if data.fragmentos then
        addSpecies("🧩 MẢNH VỠ", data.fragmentos)
    end
    
    if data.sadn then
        addSpecies("🧬 S-ADN", data.sadn)
    end
    
    -- TRANG TRÍ
    if data.decoraciones then
        if data.decoraciones.comunes then addSpecies("🔮 TRANG TRÍ - Thường", data.decoraciones.comunes) end
        if data.decoraciones.vip then addSpecies("🔮 TRANG TRÍ - VIP", data.decoraciones.vip) end
        if data.decoraciones.limitadas then addSpecies("🔮 TRANG TRÍ - Giới hạn", data.decoraciones.limitadas) end
        if data.decoraciones.estatuas_jefe then addSpecies("🔮 TRANG TRÍ - Tượng Boss", data.decoraciones.estatuas_jefe) end
        if data.decoraciones.estatuas_jefe_doradas then addSpecies("🔮 TRANG TRÍ - Tượng Vàng", data.decoraciones.estatuas_jefe_doradas) end
    end
    
    -- TÒA NHÀ
    if data.edificios then
        if data.edificios.comunes then addSpecies("🏢 TÒA NHÀ - Thường", data.edificios.comunes) end
        if data.edificios.vip then addSpecies("🏢 TÒA NHÀ - VIP", data.edificios.vip) end
    end
    
    groupsLoaded = true
    gg.toast("✅ Đã tải " .. #groups .. " nhóm ID từ database!")
    return true
end

function getGroups()
    if not groupsLoaded then
        if not loadGroupsFromDatabase() then
            return {}
        end
    end
    return groups
end

------------------------------------------------------
-- COPY ID
------------------------------------------------------
function copyToClipboard(text)
    gg.copyText(text)
    print("📋 Đã copy: " .. text)
end

function showSpeciesList(groupIndex, searchTerm)
    local group = groups[groupIndex]
    if not group then
        gg.alert("❌ Nhóm không tồn tại!")
        return
    end
    
    local speciesList = group.species
    local filtered = {}
    if searchTerm and searchTerm ~= "" then
        for _, s in ipairs(speciesList) do
            if string.find(string.lower(s[1]), searchTerm) then
                table.insert(filtered, s)
            end
        end
    else
        filtered = speciesList
    end
    if #filtered == 0 then
        print("❌ Không tìm thấy.")
        return
    end
    local menuItems = {}
    for _, s in ipairs(filtered) do
        table.insert(menuItems, s[1] .. " → " .. s[2])
    end
    table.insert(menuItems, "━━━━━━━━━━━━━━━━━━━━")
    table.insert(menuItems, "😀 TÌM TRONG HỆ")
    table.insert(menuItems, "◀️ QUAY LẠI")
    local choice = gg.choice(menuItems, nil, group.name .. " (" .. #filtered .. ")")
    if not choice then return end
    if choice == #menuItems then return end
    if choice == #menuItems - 1 then
        local newSearch = gg.prompt({"Nhập tên:"}, {""}, {"text"})
        if newSearch and newSearch[1] ~= "" then
            showSpeciesList(groupIndex, string.lower(newSearch[1]))
        end
        return
    end
    local selected = filtered[choice]
    if selected then
        copyToClipboard(selected[2])
        print("✅ Đã copy: " .. selected[1] .. " (" .. selected[2] .. ")")
    end
end

function globalSearch()
    local searchTerm = gg.prompt({"😀 TÌM KIẾM TOÀN BỘ:"}, {""}, {"text"})
    if not searchTerm or searchTerm[1] == "" then return end
    local term = string.lower(searchTerm[1])
    local results = {}
    for gIdx, group in ipairs(groups) do
        for _, s in ipairs(group.species) do
            if string.find(string.lower(s[1]), term) then
                table.insert(results, {group.name, s[1], s[2]})
            end
        end
    end
    if #results == 0 then
        print("❌ Không tìm thấy.")
        return
    end
    local menuItems = {}
    for _, r in ipairs(results) do
        table.insert(menuItems, r[1] .. " • " .. r[2] .. " → " .. r[3])
    end
    table.insert(menuItems, "━━━━━━━━━━━━━━━━━━━━")
    table.insert(menuItems, "◀️ QUAY LẠI")
    local choice = gg.choice(menuItems, nil, "😀 Kết quả (" .. #results .. ")")
    if choice and choice ~= #menuItems then
        copyToClipboard(results[choice][3])
        print("✅ Đã copy: " .. results[choice][2] .. " (" .. results[choice][3] .. ")")
    end
end

function showCopyIDMenu()
    local gm = {}
    for _, g in ipairs(groups) do table.insert(gm, g.name .. " (" .. #g.species .. ")") end
    table.insert(gm, "🔍 TÌM KIẾM TOÀN BỘ")
    table.insert(gm, "◀️ QUAY LẠI")
    local gc = gg.choice(gm, nil, "📋 COPY ID")
    if not gc or gc == #gm then return end
    if gc == #gm - 1 then globalSearch() else showSpeciesList(gc) end
end

------------------------------------------------------
-- UNLOCK
------------------------------------------------------
local allPairs = {}
local currentKey = 765061825
local unlockDone = false

function getDinoName(id)
    if not groupsLoaded then
        loadGroupsFromDatabase()
    end
    
    for _, group in ipairs(groups) do
        for _, s in ipairs(group.species) do
            if tonumber(s[2]) == id then return s[1] end
        end
    end
    return "Không rõ (ID: " .. id .. ")"
end

function initUnlock()
    if unlockDone then return end
    unlockDone = true
    gg.clearResults()
    gg.searchNumber("765061825;10::5", gg.TYPE_DWORD)
    local r = gg.getResults(gg.getResultsCount())
    for i, v in ipairs(r) do
        if v.value == 10 then v.value = 40; gg.setValues({v}); gg.addListItems({v}) end
    end
    gg.toast("✅ Đã sửa 10 → 40")
    
    gg.clearResults()
    gg.searchNumber("765061825;40::5", gg.TYPE_DWORD)
    local s = gg.getResults(gg.getResultsCount())
    if #s > 0 then
        gg.addListItems(s)
        allPairs = {}
        for i, a in ipairs(s) do
            if a.value == currentKey then
                for j, b in ipairs(s) do
                    if b.value == 40 and math.abs(a.address - b.address) == 4 then
                        table.insert(allPairs, {key = a, value = b})
                    end
                end
            end
        end
        gg.toast("🔍 Tìm thấy " .. #allPairs .. " cặp")
    end
end

function selectDinoFromGroups()
    if not groupsLoaded then
        gg.toast("🔄 Đang tải danh sách từ database...")
        if not loadGroupsFromDatabase() then
            gg.alert("❌ Không thể tải database, kiểm tra kết nối Internet.")
            return nil
        end
    end
    
    if #groups == 0 then
        gg.alert("❌ Danh sách trống, vui lòng kiểm tra kết nối và thử lại.")
        return nil
    end
    
    local gm = {}
    for _, g in ipairs(groups) do 
        table.insert(gm, g.name .. " (" .. #g.species .. ")") 
    end
    table.insert(gm, "🔍 TÌM KIẾM TÊN")
    table.insert(gm, "◀️ QUAY LẠI")
    
    local gc = gg.choice(gm, nil, "🦖 CHỌN KHỦNG LONG (" .. #groups .. " nhóm)")
    if not gc or gc == #gm then return nil end
    
    if gc == #gm - 1 then
        local st = gg.prompt({"🔍 Nhập tên:"}, {""}, {"text"})
        if st and st[1] ~= "" then
            local term = string.lower(st[1])
            local found = {}
            for _, g in ipairs(groups) do
                for _, s in ipairs(g.species) do
                    if string.find(string.lower(s[1]), term) then 
                        table.insert(found, {g.name, s[1], s[2]}) 
                    end
                end
            end
            if #found > 0 then
                local fm = {}
                for _, f in ipairs(found) do 
                    table.insert(fm, f[1] .. " • " .. f[2] .. " → " .. f[3]) 
                end
                table.insert(fm, "◀️ QUAY LẠI")
                local fc = gg.choice(fm, nil, "🔍 KẾT QUẢ (" .. #found .. ")")
                if fc and fc ~= #fm then 
                    return found[fc][3] 
                end
            else 
                gg.toast("❌ Không tìm thấy") 
            end
        end
        return nil
    end
    
    local group = groups[gc]
    if not group or #group.species == 0 then
        gg.alert("❌ Nhóm này trống!")
        return nil
    end
    
    local sm = {}
    for _, s in ipairs(group.species) do 
        table.insert(sm, s[1] .. " → " .. s[2]) 
    end
    table.insert(sm, "🔍 TÌM TRONG NHÓM")
    table.insert(sm, "◀️ QUAY LẠI")
    
    local sc = gg.choice(sm, nil, group.name .. " (" .. #group.species .. ")")
    if not sc or sc == #sm then return nil end
    
    if sc == #sm - 1 then
        local st = gg.prompt({"🔍 Nhập tên:"}, {""}, {"text"})
        if st and st[1] ~= "" then
            local term = string.lower(st[1])
            local filtered = {}
            for _, s in ipairs(group.species) do
                if string.find(string.lower(s[1]), term) then 
                    table.insert(filtered, s) 
                end
            end
            if #filtered > 0 then
                local fm = {}
                for _, f in ipairs(filtered) do 
                    table.insert(fm, f[1] .. " → " .. f[2]) 
                end
                table.insert(fm, "◀️ QUAY LẠI")
                local fc = gg.choice(fm, nil, "🔍 KẾT QUẢ (" .. #filtered .. ")")
                if fc and fc ~= #fm then 
                    return filtered[fc][2] 
                end
            end
        end
        return nil
    end
    
    return group.species[sc][2]
end

------------------------------------------------------
-- DINO HERO
------------------------------------------------------
local heroList = {
    {name="Blue", value=1701},
    {name="DILOPHOSAURUS", value=396},
    {name="GALLIMIMUS", value=396},
    {name="POSTOSUCHUS", value=552},
    {name="PTERANODON", value=1520},
    {name="Rexy", value=2011},
    {name="TRICERATOPS", value=274},
    {name="SMOOTHIE", value=4680},
    {name="Alanqa", value=217},
    {name="PURUSSAURUS", value=2790},
    {name="Spinosaurus", value=978}, 
}

function scriptDinoHero()
    while true do
        local options = {}
        for _, h in ipairs(heroList) do
            table.insert(options, h.name.." ("..h.value..")")
        end
        table.insert(options, "━━━━━━━━━━━━━━━━━━━━")
        table.insert(options, "✏️ NHẬP GIÁ TRỊ TÙY CHỈNH")
        table.insert(options, "◀️ QUAY LẠI")
        
        local choice = gg.choice(options, nil, "⚔️ DINO HERO ⚔️")
        if not choice or choice == #options then break end
        
        local heroValue = nil
        if choice == #options - 1 then
            local input = gg.prompt({"Nhập giá trị hero:"}, {"396"}, {"number"})
            if not input or not input[1] then break end
            heroValue = input[1]
        else
            heroValue = heroList[choice].value
        end
        
        gg.clearResults()
        gg.searchNumber("3;10;"..heroValue.."::17", gg.TYPE_DWORD)
        gg.refineNumber(heroValue, gg.TYPE_DWORD)
        local allResults = gg.getResults(gg.getResultsCount())
        
        if #allResults == 0 then
            gg.toast("❌ Không tìm thấy hero với giá trị "..heroValue)
        else
            local copies = {}
            for _, v in ipairs(allResults) do
                v.freeze = true 
                local copyAddr = v.address + 0x4C
                table.insert(copies, {
                    address = copyAddr,
                    flags = gg.TYPE_DWORD,
                    value = "6",
                    freeze = true
                })
            end

            local allToSave = {}
            for _, v in ipairs(allResults) do table.insert(allToSave, v) end
            for _, v in ipairs(copies) do table.insert(allToSave, v) end

            gg.setValues(allToSave)
            gg.addListItems(allToSave)
            gg.toast("✅ Tìm thấy "..#allResults.." base & Đã tạo Copy = 6") 
        end
    end
end

------------------------------------------------------
-- MẢNH NÂNG CẤP BOSS
------------------------------------------------------
function scriptManaNangCapBoss()
    gg.setRanges(gg.REGION_JAVA_HEAP | gg.REGION_C_HEAP | gg.REGION_C_ALLOC | 
                 gg.REGION_C_DATA | gg.REGION_C_BSS | gg.REGION_ANONYMOUS | 
                 gg.REGION_JAVA | gg.REGION_STACK | gg.REGION_ASHMEM | 
                 gg.REGION_OTHER)

    local input = gg.prompt({
        "Nhập giá trị xuxu:",
        "(Nhấn Cancel để thoát)"
    }, {
        [1] = ""
    }, {
        [1] = "number"
    })

    if input == nil then
        print("\n👋 Đã thoát!")
        return
    end

    local searchVal = tonumber(input[1])
    local fixedVal = 377287197

    if not searchVal then
        print("❌ Giá trị không hợp lệ!")
        return
    end

    gg.clearResults()
    gg.searchNumber(searchVal .. ";" .. fixedVal, gg.TYPE_DWORD)
    local groupResults = gg.getResults(500)

    if #groupResults == 0 then
        print("❌ Không tìm thấy")
        return
    end

    local groupAddrs = {}
    for i, r in ipairs(groupResults) do
        groupAddrs[r.address] = true
    end

    gg.clearResults()
    gg.searchNumber(tostring(searchVal), gg.TYPE_DWORD)
    local filterResults = gg.getResults(500)

    local finalResults = {}
    for i, r in ipairs(filterResults) do
        if groupAddrs[r.address] then
            table.insert(finalResults, r)
        end
    end

    if #finalResults == 0 then
        print("❌ Không tìm thấy kết quả khớp")
        return
    end

    local chooseFragment = gg.choice({
        "🔴 Mảnh nâng cấp BOSS (37)",
        "🔵 Mảnh nâng cấp BOSS (38)",
        "❌ Hủy"
    }, nil, "Chọn Mảnh:")

    if chooseFragment == 3 then
        print("❌ Đã hủy")
        return
    end

    local confirm = gg.choice({
        "✅ Sửa TẤT CẢ (" .. #finalResults .. " kết quả)",
        "❌ Hủy"
    }, nil, "Xác nhận sửa?")

    if confirm == 2 then
        print("❌ Đã hủy")
        return
    end

    local batch = {}

    for i, r in ipairs(finalResults) do
        local addrFragment = r.address - 0x4
        local addrGold = r.address
        
        local value = 0
        
        if chooseFragment == 1 then
            value = 37
        elseif chooseFragment == 2 then
            value = 38
        end
        
        table.insert(batch, {
            address = addrFragment,
            flags = gg.TYPE_DWORD,
            value = value
        })
        
        table.insert(batch, {
            address = addrGold,
            flags = gg.TYPE_DWORD,
            value = 999999999
        })
    end

    if #batch > 0 then
        gg.setValues(batch)
        gg.clearResults()
        gg.clearList()
        print("✅ ĐÃ XONG!")
    end
end

------------------------------------------------------
-- TRAO ĐỔI
------------------------------------------------------
local TRADE_DB_URL = "https://raw.githubusercontent.com/Hituong/jwtg_trade_database.lua.txt/refs/heads/main/jwtg_trade_database.lua.txt?t=" .. os.time()
local TRADE_COIN_HEX = "00000005hD"
local TRADE_MAX = 99999999
local SEARCH_DELAY = 600
local ALL_REGIONS = gg.REGION_JAVA_HEAP | gg.REGION_C_HEAP | gg.REGION_C_ALLOC | gg.REGION_C_DATA | gg.REGION_C_BSS | gg.REGION_PPSSPP | gg.REGION_ANONYMOUS | gg.REGION_JAVA | gg.REGION_STACK | gg.REGION_ASHMEM | gg.REGION_VIDEO | gg.REGION_OTHER
local SAFE_MODE = false

local TYPE = {
    DINOSAURIO = 0,
    EDIFICIO = 1,
    DECORACION = 2,
    ADN = 3,
    COMIDA = 4,
    MONEDA = 5,
    EFECTIVO = 6,
    PUNTOS_FIDELIDAD = 7,
    ADN_JEFE = 8,
    AMBAR = 9,
    FRAGMENTO = 10,
    MOD = 11,
    S_ADN = 12
}

function loadTradeDatabase()
    local response = gg.makeRequest(TRADE_DB_URL)
    if response == nil or response.content == nil then
        gg.alert("❌ Không thể tải database, kiểm tra kết nối Internet.")
        return false
    end

    local chunk = load(response.content)
    if chunk == nil then
        gg.alert("❌ Lỗi đọc database!")
        return false
    end

    tradeDB = chunk()
    if tradeDB == nil then
        gg.alert("❌ Database không hợp lệ!")
        return false
    end

    gg.toast("✅ Database đã tải thành công!")
    return true
end

function getDB()
    if tradeDB == nil then
        return loadTradeDatabase()
    end
    return true
end

function applyTradeReceive(actual, nuevo, mainCode, receiveAmount, secondCode)
    if secondCode == nil then secondCode = 0 end
    if mainCode == nil then mainCode = 0 end
    
    local busqueda = tostring(actual)..";"..TRADE_COIN_HEX..":5"

    gg.clearResults()
    gg.setRanges(ALL_REGIONS)
    gg.toast("🔍 Đang tìm kiếm giao dịch...")
    gg.searchNumber(busqueda, gg.TYPE_DWORD)
    gg.sleep(SEARCH_DELAY)

    local count = gg.getResultsCount()
    if count == 0 then
        gg.alert("❌ Không tìm thấy kết quả, vào phần Giao dịch trong game.")
        return
    end

    local results = gg.getResults(count)
    local edit = {}

    for i, v in ipairs(results) do
        if tonumber(v.value) == tonumber(actual) then
            table.insert(edit, {address = v.address, flags = gg.TYPE_DWORD, value = tostring(nuevo)})
            table.insert(edit, {address = v.address + 0x8, flags = gg.TYPE_DWORD, value = tostring(secondCode)})
            table.insert(edit, {address = v.address + 0xC, flags = gg.TYPE_DWORD, value = tostring(receiveAmount)})
            table.insert(edit, {address = v.address + 0x10, flags = gg.TYPE_DWORD, value = tostring(mainCode)})
        end
    end

    if #edit == 0 then
        gg.alert("❌ Không tìm thấy giá trị chính xác!")
        return
    end

    if SAFE_MODE then
        gg.alert("🛡️ CHẾ ĐỘ AN TOÀN ĐANG BẬT, không thay đổi bộ nhớ.")
        return
    end

    gg.setValues(edit)
    gg.clearResults()
    gg.toast("✅ Giao dịch thành công!")
end

function selectSimpleReceive(nombre, secondCode, actual, nuevo)
    local cantidad = gg.prompt(
        {"📦 Số lượng "..nombre.." muốn nhận:"},
        {"99999999"},
        {"number"}
    )
    if cantidad == nil then return end
    applyTradeReceive(actual, nuevo, 0, cantidad[1], secondCode)
end

function decorateOptionName(name, titulo)
    if name == nil then return "" end
    if string.find(titulo, "⚔️ Mods tấn công") and not string.find(name, "⚔️") then
        return "⚔️ "..name
    elseif string.find(titulo, "🛡️ Mods phòng thủ") and not string.find(name, "🛡️") then
        return "🛡️ "..name
    elseif string.find(titulo, "🛠️ Mods hỗ trợ") and not string.find(name, "🛠️") then
        return "🛠️ "..name
    elseif string.find(titulo, "❤️ Mods hồi phục") and not string.find(name, "❤️") then
        return "❤️ "..name
    end
    return name
end

function selectReceiveItem(lista, actual, nuevo, titulo, tipo)
    if lista == nil or #lista == 0 then
        gg.alert("📭 Danh sách trống!")
        return "volver"
    end

    local opciones = {"⬅ Quay lại"}
    for i, item in ipairs(lista) do
        table.insert(opciones, decorateOptionName(item[1], titulo))
    end

    local menu = gg.choice(opciones, nil, titulo)
    if menu == nil then
        gg.setVisible(false)
        return "cancelar"
    end
    if menu == 1 then return "volver" end

    local item = lista[menu - 1]
    local cantidad = gg.prompt(
        {"📦 Số lượng bạn muốn nhận:"},
        {"1"},
        {"number"}
    )

    if cantidad == nil then
        gg.setVisible(false)
        return "cancelar"
    end

    applyTradeReceive(actual, nuevo, item[2], cantidad[1], tipo)
    return "volver"
end

function openList(lista, actual, nuevo, titulo, volver, tipo)
    if not getDB() then return end
    local accion = selectReceiveItem(lista, actual, nuevo, titulo, tipo)
    if accion == "volver" then
        volver(actual, nuevo)
    elseif accion == "cancelar" then
        gg.setVisible(false)
        return
    end
end

function searchTradeItem(actual, nuevo)
    if not getDB() then return end

    local input = gg.prompt(
        {"🔎 Tìm kiếm tên vật phẩm:"},
        {""},
        {"text"}
    )

    if input == nil then
        showReceiveMenu(actual, nuevo)
        return
    end

    local query = normalizeSearchText(input[1])

    if query == "" then
        gg.alert("❌ Bạn phải nhập từ khóa để tìm kiếm!")
        showReceiveMenu(actual, nuevo)
        return
    end

    local results = buildSearchResults(query)
    local selected = chooseSearchResult(results, "🔎 Kết quả tìm kiếm")

    if selected == nil then
        return
    end

    if selected == "volver" then
        showReceiveMenu(actual, nuevo)
        return
    end

    local cantidad = gg.prompt(
        {"📦 Số lượng bạn muốn nhận:"},
        {"1"},
        {"number"}
    )

    if cantidad == nil then
        gg.setVisible(false)
        return
    end

    local item = selected.item
    local tipo = selected.tipoCode or TYPE.DINOSAURIO
    applyTradeReceive(actual, nuevo, item[2], cantidad[1], tipo)
    showReceiveMenu(actual, nuevo)
end

function normalizeSearchText(text)
    if text == nil then return "" end
    text = tostring(text)
    text = string.lower(text)
    return text
end

function addSearchResultsFromList(lista, results, query, tipo, tipoCode)
    if lista == nil then return end

    for i, item in ipairs(lista) do
        if type(item) == "table" and item[1] ~= nil then
            local name = tostring(item[1])
            local cleanName = normalizeSearchText(name)
            if string.find(cleanName, query, 1, true) then
                table.insert(results, {
                    name = name,
                    item = item,
                    tipo = tipo,
                    tipoCode = tipoCode
                })
            end
        end
    end
end

function scanSearchTable(node, results, query, tipo, tipoCode)
    if node == nil or type(node) ~= "table" then return end

    if type(node[1]) == "table" and node[1][1] ~= nil then
        addSearchResultsFromList(node, results, query, tipo, tipoCode)
        return
    end

    for k, v in pairs(node) do
        if type(v) == "table" then
            scanSearchTable(v, results, query, tipo, tipoCode)
        end
    end
end

function buildSearchResults(query)
    local results = {}
    local q = normalizeSearchText(query)

    if tradeDB.dinosaurios ~= nil then
        scanSearchTable(tradeDB.dinosaurios, results, q, "🦖 Khủng long", TYPE.DINOSAURIO)
    end

    if tradeDB.edificios ~= nil then
        scanSearchTable(tradeDB.edificios, results, q, "🏢 Tòa nhà", TYPE.EDIFICIO)
    end

    if tradeDB.decoraciones ~= nil then
        scanSearchTable(tradeDB.decoraciones, results, q, "🔮 Trang trí", TYPE.DECORACION)
    end

    if tradeDB.mods ~= nil then
        scanSearchTable(tradeDB.mods, results, q, "⚔️ Mods", TYPE.MOD)
    end

    if tradeDB.fragmentos ~= nil then
        scanSearchTable(tradeDB.fragmentos, results, q, "🧩 Mảnh vỡ", TYPE.FRAGMENTO)
    end

    if tradeDB.sadn ~= nil then
        scanSearchTable(tradeDB.sadn, results, q, "🧬 S-ADN", TYPE.S_ADN)
    end

    return results
end

function chooseSearchResult(results, title)
    if results == nil or #results == 0 then
        gg.alert("❌ Không tìm thấy kết quả!")
        return nil
    end

    local opciones = {"⬅ Quay lại"}

    for i, result in ipairs(results) do
        table.insert(opciones, "["..result.tipo.."] "..result.name)
    end

    local menu = gg.choice(opciones, nil, title)

    if menu == nil then
        gg.setVisible(false)
        return nil
    end

    if menu == 1 then
        return "volver"
    end

    return results[menu - 1]
end

function enterManualID(actual, nuevo)
    local idPrompt = gg.prompt(
        {"⌨️ Nhập ID vật phẩm (VD: 1701):"},
        {""},
        {"number"}
    )
    if not idPrompt or not idPrompt[1] then
        showReceiveMenu(actual, nuevo)
        return
    end
    local manualID = idPrompt[1]

    local qtyPrompt = gg.prompt(
        {"📦 Nhập số lượng muốn nhận:"},
        {"1"},
        {"number"}
    )
    if not qtyPrompt or not qtyPrompt[1] then
        showReceiveMenu(actual, nuevo)
        return
    end
    local quantity = qtyPrompt[1]

    local typeMenu = gg.choice({
        "🦖 Khủng long (Dino)",
        "🏢 Tòa nhà (Building)",
        "🔮 Trang trí (Decoration)",
        "🧬 ADN",
        "⚔️ Mods",
        "🧩 Mảnh vỡ",
        "🧬 S-ADN",
        "⬅ Quay lại"
    }, nil, "Chọn loại vật phẩm (ID: "..manualID..")")

    if not typeMenu or typeMenu == 8 then
        showReceiveMenu(actual, nuevo)
        return
    end

    local typeMap = {
        [1] = TYPE.DINOSAURIO, [2] = TYPE.EDIFICIO, [3] = TYPE.DECORACION,
        [4] = TYPE.ADN, [5] = TYPE.MOD, [6] = TYPE.FRAGMENTO, [7] = TYPE.S_ADN
    }
    local selectedType = typeMap[typeMenu]

    applyTradeReceive(actual, nuevo, manualID, quantity, selectedType)
    showReceiveMenu(actual, nuevo)
end

function showReceiveMenu(actual, nuevo)
    if tradeDB == nil then
        if not loadTradeDatabase() then
            return
        end
    end

    local menu = gg.choice({
        "⬅ Quay lại",
        "⌨️ Nhập ID thủ công",
        "🔎 Tìm kiếm",
        "🦖 Khủng long",
        "🏢 Tòa nhà",
        "🔮 Trang trí",
        "🧬 ADN",
        "🥩 Thức ăn",
        "🪙 Xu",
        "💵 Tiền mặt",
        "💎 Điểm trung thành",
        "🧪 ADN Boss",
        "🦟 Hổ phách",
        "🧩 Mảnh vỡ",
        "⚔️ Mods",
        "🧬 S-ADN"
    }, nil, "🔁 NHẬN VẬT PHẨM")

    if menu == nil then return end

    if menu == 1 then
        return
    elseif menu == 2 then
        enterManualID(actual, nuevo)
    elseif menu == 3 then
        searchTradeItem(actual, nuevo)
    elseif menu == 4 then
        showDinoMenuTrade(actual, nuevo)
    elseif menu == 5 then
        showBuildingMenuTrade(actual, nuevo)
    elseif menu == 6 then
        showDecorationMenuTrade(actual, nuevo)
    elseif menu == 7 then
        selectSimpleReceive("🧬 ADN", TYPE.ADN, actual, nuevo)
        showReceiveMenu(actual, nuevo)
    elseif menu == 8 then
        selectSimpleReceive("🥩 Thức ăn", TYPE.COMIDA, actual, nuevo)
        showReceiveMenu(actual, nuevo)
    elseif menu == 9 then
        selectSimpleReceive("🪙 Xu", TYPE.MONEDA, actual, nuevo)
        showReceiveMenu(actual, nuevo)
    elseif menu == 10 then
        selectSimpleReceive("💵 Tiền mặt", TYPE.EFECTIVO, actual, nuevo)
        showReceiveMenu(actual, nuevo)
    elseif menu == 11 then
        selectSimpleReceive("💎 Điểm trung thành", TYPE.PUNTOS_FIDELIDAD, actual, nuevo)
        showReceiveMenu(actual, nuevo)
    elseif menu == 12 then
        selectSimpleReceive("🧪 ADN Boss", TYPE.ADN_JEFE, actual, nuevo)
        showReceiveMenu(actual, nuevo)
    elseif menu == 13 then
        selectSimpleReceive("🦟 Hổ phách", TYPE.AMBAR, actual, nuevo)
        showReceiveMenu(actual, nuevo)
    elseif menu == 14 then
        if tradeDB.fragmentos then
            openList(tradeDB.fragmentos, actual, nuevo, "🧩 Mảnh vỡ", showReceiveMenu, TYPE.FRAGMENTO)
        else
            gg.alert("❌ Không có dữ liệu!")
            showReceiveMenu(actual, nuevo)
        end
    elseif menu == 15 then
        showModMenuTrade(actual, nuevo)
    elseif menu == 16 then
        if tradeDB.sadn then
            openList(tradeDB.sadn, actual, nuevo, "🧬 S-ADN", showReceiveMenu, TYPE.S_ADN)
        else
            gg.alert("❌ Không có dữ liệu!")
            showReceiveMenu(actual, nuevo)
        end
    end
end

function showDinoMenuTrade(actual, nuevo)
    local menu = gg.choice({
        "⬅ Quay lại",
        "🩸 Siêu lai tạo",
        "🦖 Trên cạn",
        "🌊 Dưới nước",
        "🦣 Kỷ băng hà",
        "😈 Boss"
    }, nil, "🔁 NHẬN / 🦖 KHỦNG LONG")

    if menu == nil then return end
    if not getDB() then return end

    if menu == 1 then
        showReceiveMenu(actual, nuevo)
    elseif menu == 2 then
        openList(tradeDB.dinosaurios.super_hibridos, actual, nuevo, "🩸 Siêu lai tạo", showDinoMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 3 then
        showTerrestrialMenuTrade(actual, nuevo)
    elseif menu == 4 then
        showAquaticMenuTrade(actual, nuevo)
    elseif menu == 5 then
        showCenozoicMenuTrade(actual, nuevo)
    elseif menu == 6 then
        openList(tradeDB.dinosaurios.boss, actual, nuevo, "😈 Boss", showDinoMenuTrade, TYPE.DINOSAURIO)
    end
end

function showTerrestrialMenuTrade(actual, nuevo)
    local menu = gg.choice({
        "⬅ Quay lại",
        "🦖 Lai tạo",
        "🦖 Không lai tạo"
    }, nil, "🦖 Khủng long / Trên cạn")

    if menu == nil then return end

    if menu == 1 then
        showDinoMenuTrade(actual, nuevo)
    elseif menu == 2 then
        showTerrestrialHybridMenuTrade(actual, nuevo)
    elseif menu == 3 then
        showTerrestrialNormalMenuTrade(actual, nuevo)
    end
end

function showTerrestrialHybridMenuTrade(actual, nuevo)
    local menu = gg.choice({
        "⬅ Quay lại",
        "🥩 Ăn thịt H",
        "🌿 Ăn cỏ H",
        "🦅 Khủng long cánh H",
        "🐊 Lưỡng cư H"
    }, nil, "🦖 Trên cạn / Lai tạo")

    if menu == nil then return end
    if menu == 1 then showTerrestrialMenuTrade(actual, nuevo) return end
    if not getDB() then return end

    local data = tradeDB.dinosaurios.terrestres.hibridos

    if menu == 2 then
        openList(data.carnivoros_h, actual, nuevo, "🥩 Ăn thịt H", showTerrestrialHybridMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 3 then
        openList(data.herviboros_h, actual, nuevo, "🌿 Ăn cỏ H", showTerrestrialHybridMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 4 then
        openList(data.pterosaurios_h, actual, nuevo, "🦅 Khủng long cánh H", showTerrestrialHybridMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 5 then
        openList(data.anfibios_h, actual, nuevo, "🐊 Lưỡng cư H", showTerrestrialHybridMenuTrade, TYPE.DINOSAURIO)
    end
end

function showTerrestrialNormalMenuTrade(actual, nuevo)
    local menu = gg.choice({
        "⬅ Quay lại",
        "🥩 Ăn thịt",
        "🌿 Ăn cỏ",
        "🦅 Khủng long cánh",
        "🐊 Lưỡng cư"
    }, nil, "🦖 Trên cạn / Không lai tạo")

    if menu == nil then return end
    if menu == 1 then showTerrestrialMenuTrade(actual, nuevo) return end
    if not getDB() then return end

    local data = tradeDB.dinosaurios.terrestres.no_hibridos

    if menu == 2 then
        openList(data.carnivoros, actual, nuevo, "🥩 Ăn thịt", showTerrestrialNormalMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 3 then
        openList(data.herviboros, actual, nuevo, "🌿 Ăn cỏ", showTerrestrialNormalMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 4 then
        openList(data.pterosaurios, actual, nuevo, "🦅 Khủng long cánh", showTerrestrialNormalMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 5 then
        openList(data.anfibios, actual, nuevo, "🐊 Lưỡng cư", showTerrestrialNormalMenuTrade, TYPE.DINOSAURIO)
    end
end

function showAquaticMenuTrade(actual, nuevo)
    local menu = gg.choice({
        "⬅ Quay lại",
        "🌊 Lai tạo",
        "🌊 Không lai tạo"
    }, nil, "🌊 Khủng long / Dưới nước")

    if menu == nil then return end

    if menu == 1 then
        showDinoMenuTrade(actual, nuevo)
    elseif menu == 2 then
        showAquaticHybridMenuTrade(actual, nuevo)
    elseif menu == 3 then
        showAquaticNormalMenuTrade(actual, nuevo)
    end
end

function showAquaticHybridMenuTrade(actual, nuevo)
    local menu = gg.choice({
        "⬅ Quay lại",
        "💧 Mặt nước H",
        "🐚 Rạn san hô H",
        "🕳️ Hang động H"
    }, nil, "🌊 Dưới nước / Lai tạo")

    if menu == nil then return end
    if menu == 1 then showAquaticMenuTrade(actual, nuevo) return end
    if not getDB() then return end

    local data = tradeDB.dinosaurios.acuaticos.hibridos

    if menu == 2 then
        openList(data.superficie_h, actual, nuevo, "💧 Mặt nước H", showAquaticHybridMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 3 then
        openList(data.arrecife_h, actual, nuevo, "🐚 Rạn san hô H", showAquaticHybridMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 4 then
        openList(data.cueva_h, actual, nuevo, "🕳️ Hang động H", showAquaticHybridMenuTrade, TYPE.DINOSAURIO)
    end
end

function showAquaticNormalMenuTrade(actual, nuevo)
    local menu = gg.choice({
        "⬅ Quay lại",
        "💧 Mặt nước",
        "🐚 Rạn san hô",
        "🕳️ Hang động"
    }, nil, "🌊 Dưới nước / Không lai tạo")

    if menu == nil then return end
    if menu == 1 then showAquaticMenuTrade(actual, nuevo) return end
    if not getDB() then return end

    local data = tradeDB.dinosaurios.acuaticos.no_hibridos

    if menu == 2 then
        openList(data.superficie, actual, nuevo, "💧 Mặt nước", showAquaticNormalMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 3 then
        openList(data.arrecife, actual, nuevo, "🐚 Rạn san hô", showAquaticNormalMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 4 then
        openList(data.cueva, actual, nuevo, "🕳️ Hang động", showAquaticNormalMenuTrade, TYPE.DINOSAURIO)
    end
end

function showCenozoicMenuTrade(actual, nuevo)
    local menu = gg.choice({
        "⬅ Quay lại",
        "🦣 Lai tạo",
        "🦣 Không lai tạo"
    }, nil, "🦣 Khủng long / Kỷ băng hà")

    if menu == nil then return end

    if menu == 1 then
        showDinoMenuTrade(actual, nuevo)
    elseif menu == 2 then
        showCenozoicHybridMenuTrade(actual, nuevo)
    elseif menu == 3 then
        showCenozoicNormalMenuTrade(actual, nuevo)
    end
end

function showCenozoicHybridMenuTrade(actual, nuevo)
    local menu = gg.choice({
        "⬅ Quay lại",
        "❄️ Tuyết H",
        "🌵 Xa van H",
        "🗻 Hang động H"
    }, nil, "🦣 Kỷ băng hà / Lai tạo")

    if menu == nil then return end
    if menu == 1 then showCenozoicMenuTrade(actual, nuevo) return end
    if not getDB() then return end

    local data = tradeDB.dinosaurios.cenozoicos.hibridos

    if menu == 2 then
        openList(data.nieves_h, actual, nuevo, "❄️ Tuyết H", showCenozoicHybridMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 3 then
        openList(data.sabanas_h, actual, nuevo, "🌵 Xa van H", showCenozoicHybridMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 4 then
        openList(data.cavernas_h, actual, nuevo, "🗻 Hang động H", showCenozoicHybridMenuTrade, TYPE.DINOSAURIO)
    end
end

function showCenozoicNormalMenuTrade(actual, nuevo)
    local menu = gg.choice({
        "⬅ Quay lại",
        "❄️ Tuyết",
        "🌵 Xa van",
        "🗻 Hang động"
    }, nil, "🦣 Kỷ băng hà / Không lai tạo")

    if menu == nil then return end
    if menu == 1 then showCenozoicMenuTrade(actual, nuevo) return end
    if not getDB() then return end

    local data = tradeDB.dinosaurios.cenozoicos.no_hibridos

    if menu == 2 then
        openList(data.nieves, actual, nuevo, "❄️ Tuyết", showCenozoicNormalMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 3 then
        openList(data.sabanas, actual, nuevo, "🌵 Xa van", showCenozoicNormalMenuTrade, TYPE.DINOSAURIO)
    elseif menu == 4 then
        openList(data.cavernas, actual, nuevo, "🗻 Hang động", showCenozoicNormalMenuTrade, TYPE.DINOSAURIO)
    end
end

function showBuildingMenuTrade(actual, nuevo)
    local menu = gg.choice({
        "⬅ Quay lại",
        "🏢 Tòa nhà thường",
        "🏢 Tòa nhà VIP"
    }, nil, "🔁 NHẬN / 🏢 TÒA NHÀ")

    if menu == nil then return end
    if menu == 1 then showReceiveMenu(actual, nuevo) return end
    if not getDB() then return end

    if menu == 2 then
        openList(tradeDB.edificios.comunes, actual, nuevo, "🏢 Tòa nhà thường", showBuildingMenuTrade, TYPE.EDIFICIO)
    elseif menu == 3 then
        openList(tradeDB.edificios.vip, actual, nuevo, "🏢 Tòa nhà VIP", showBuildingMenuTrade, TYPE.EDIFICIO)
    end
end

function showDecorationMenuTrade(actual, nuevo)
    local menu = gg.choice({
        "⬅ Quay lại",
        "🔮 Trang trí thường",
        "🔮 Trang trí VIP",
        "🔮 Trang trí giới hạn",
        "🔮 Tượng Boss",
        "🔮 Tượng Boss Vàng"
    }, nil, "🔁 NHẬN / 🔮 TRANG TRÍ")

    if menu == nil then return end
    if menu == 1 then showReceiveMenu(actual, nuevo) return end
    if not getDB() then return end

    local data = tradeDB.decoraciones

    if menu == 2 then
        openList(data.comunes, actual, nuevo, "🔮 Trang trí thường", showDecorationMenuTrade, TYPE.DECORACION)
    elseif menu == 3 then
        openList(data.vip, actual, nuevo, "🔮 Trang trí VIP", showDecorationMenuTrade, TYPE.DECORACION)
    elseif menu == 4 then
        openList(data.limitadas, actual, nuevo, "🔮 Trang trí giới hạn", showDecorationMenuTrade, TYPE.DECORACION)
    elseif menu == 5 then
        openList(data.estatuas_jefe, actual, nuevo, "?? Tượng Boss", showDecorationMenuTrade, TYPE.DECORACION)
    elseif menu == 6 then
        openList(data.estatuas_jefe_doradas, actual, nuevo, "🔮 Tượng Boss Vàng", showDecorationMenuTrade, TYPE.DECORACION)
    end
end

function showModMenuTrade(actual, nuevo)
    local menu = gg.choice({
        "⬅ Quay lại",
        "⚔️ Mods tấn công",
        "🛡️ Mods phòng thủ",
        "🛠️ Mods hỗ trợ",
        "❤️ Mods hồi phục"
    }, nil, "🔁 NHẬN / ⚔️ MODS")

    if menu == nil then return end
    if menu == 1 then showReceiveMenu(actual, nuevo) return end
    if not getDB() then return end

    local data = tradeDB.mods

    if menu == 2 then
        openList(data.ataque, actual, nuevo, "⚔️ Mods tấn công", showModMenuTrade, TYPE.MOD)
    elseif menu == 3 then
        openList(data.defensa, actual, nuevo, "🛡️ Mods phòng thủ", showModMenuTrade, TYPE.MOD)
    elseif menu == 4 then
        openList(data.soporte, actual, nuevo, "🛠️ Mods hỗ trợ", showModMenuTrade, TYPE.MOD)
    elseif menu == 5 then
        openList(data.curacion, actual, nuevo, "❤️ Mods hồi phục", showModMenuTrade, TYPE.MOD)
    end
end

function scriptTraoDoiMoi()
    if tradeDB == nil then
        if not loadTradeDatabase() then
            return
        end
    end
    
    local input = gg.prompt(
        {"🪙 Số XU HIỆN TẠI trong giao dịch:", "🔄 Giá trị MỚI muốn đổi:"},
        {"", ""},
        {"number", "number"}
    )

    if input == nil then return end

    local actual = input[1]
    local nuevo = input[2]

    if actual == nil or actual == "" then
        gg.alert("❌ Bạn phải nhập số XU hiện tại!")
        return
    end

    if nuevo == nil or nuevo == "" then
        gg.alert("❌ Bạn phải nhập giá trị mới!")
        return
    end

    if tonumber(nuevo) > TRADE_MAX then
        nuevo = tostring(TRADE_MAX)
        gg.toast("Tối đa: 99999999")
    end

    if not SAFE_MODE then
        local confirm = gg.alert(
            "⚡ CHUẨN BỊ GIAO DỊCH\n\n" ..
            "Số XU cũ: " .. actual .. "\n" ..
            "Số XU mới: " .. nuevo .. "\n\n" ..
            "⚠️ Script sẽ TỰ ĐỘNG THAY ĐỔI!\n" ..
            "Bạn đã vào phần Giao dịch chưa?",
            "✅ Đã vào, tiếp tục", "❌ Hủy"
        )
        if confirm == nil or confirm == "❌ Hủy" then
            return
        end
    end

    showReceiveMenu(actual, nuevo)
end

------------------------------------------------------
-- TÀI NGUYÊN
------------------------------------------------------
local function scriptTaiNguyen()
    local type = gg.choice({"♥️DNA, DOLA ,COIN ,BDNA, JW, AMBER ,FOOD","⭐ Cấp độ","☀️ S-DNA","⬅️ Quay lại"}, nil, "💎 Chọn loại")
    if not type or type == 4 then return end
    local suffix = {";377287197", ";-210600260", ";2010228124"}
    local input = gg.prompt({"Giá trị cần tìm","Giá trị thay đổi"}, {"0","99999999"}, {"number","number"})
    if not input then return end
    local findVal = tonumber(input[1]); local newVal = tonumber(input[2])
    if not findVal or not newVal then gg.alert("❌ Giá trị không hợp lệ"); return end
    gg.clearResults()
    gg.searchNumber(findVal..suffix[type], gg.TYPE_DWORD)
    gg.refineNumber(findVal, gg.TYPE_DWORD)
    local count = gg.getResultsCount()
    if count == 0 then gg.alert("❌ Không tìm thấy"); return end
    local r = gg.getResults(count)
    for i, v in ipairs(r) do v.value = newVal end
    gg.setValues(r)
    gg.toast("✅ Đã đổi "..count.." giá trị")
end

------------------------------------------------------
-- TÌM KHỦNG LONG MỚI (QUÉT OFFLINE - AN TOÀN)
------------------------------------------------------
local function getValue(addr, flag)
 return gg.getValues({{address = addr, flags = flag}})[1]
end

-- Hàm đọc chuỗi an toàn, chỉ lấy ký tự in được (ASCII)
local function getStringSafe(addr, maxBytes)
 local s = ""
 for i = 1, maxBytes do
  local v = getValue(addr + i - 1, gg.TYPE_BYTE).value
  if v < 0 then v = v + 256 end
  if v == 0 then break end
  -- Chỉ lấy các ký tự hiển thị được (từ 32 đến 126)
  if v >= 32 and v <= 126 then
   s = s .. string.char(v)
  end
 end
 return s:match("^%s*(.-)%s*$")
end

function scriptQuetIDKhungLong()
    gg.toast("🔍 Đang quét ID khủng long...")
    
    gg.clearResults()
    gg.setRanges(gg.REGION_C_ALLOC)
    gg.searchNumber("2E07318BhD;626C410EhD::21", gg.TYPE_DWORD)
    
    local r = gg.getResults(1)
    if #r == 0 then
        gg.clearResults()
        gg.setRanges(gg.REGION_OTHER)
        gg.searchNumber("2E07318BhD;626C410EhD::21", gg.TYPE_DWORD)
        r = gg.getResults(1)
    end
    
    if #r == 0 then
        gg.alert("❌ Không tìm thấy mẫu (pattern) trong bộ nhớ")
        return
    end
    
    r[1].address = r[1].address - 0xC
    r = gg.getValues(r)
    
    gg.clearResults()
    gg.setRanges(gg.REGION_C_ALLOC)
    gg.searchNumber(tostring(r[1].value), gg.TYPE_DWORD)
    
    local count = gg.getResultsCount()
    if count == 0 then
        gg.clearResults()
        gg.setRanges(gg.REGION_OTHER)
        gg.searchNumber(tostring(r[1].value), gg.TYPE_DWORD)
        count = gg.getResultsCount()
    end
    
    local ptrs = gg.getResults(count)
    local dinos = {}
    
    for _, p in ipairs(ptrs) do
        local name = getStringSafe((p.address + 0x1) + 0x20, 15)
        if name ~= "" then
            local id = getValue(p.address + 0xC, gg.TYPE_DWORD).value
            table.insert(dinos, {name = name, id = id})
        end
    end
    gg.clearResults()

    if #dinos == 0 then
        gg.alert("❌ Không tìm thấy khủng long nào")
        return
    end

    local msg = "JWTG - Danh sách ID Khủng Long\n\n" ..
                "Số lượng tìm thấy: " .. #dinos .. "\n\n"
    local lines = {}
    for i, d in ipairs(dinos) do
        table.insert(lines, i .. ". " .. d.name .. " : " .. d.id)
    end
    local maxShow = 50
    for i = 1, math.min(#lines, maxShow) do
        msg = msg .. lines[i] .. "\n"
    end
    if #lines > maxShow then
        msg = msg .. "\n... (và " .. (#lines - maxShow) .. " khủng long khác)"
    end
    gg.alert(msg)
end

------------------------------------------------------
-- HÀM SỬA CẤP ĐỘ 1 > 40 (THAY THẾ BẰNG SCRIPT LẺ)
------------------------------------------------------
function scriptSuaCapDo40()
    -- Lấy TẤT CẢ kết quả đang hiển thị trên màn hình GG
    local results = gg.getResults(gg.getResultsCount())
    
    if not results or #results == 0 then
        gg.alert("❌ Màn hình GG đéo có kết quả nào!\nHãy search ra số HP (VD: 47) trước rồi mới bấm chạy script.")
        return
    end

    local edit = {}
    local found = 0
    
    for i, v in ipairs(results) do
        local hp_addr = v.address
        local lvl_addr = hp_addr - 0x0C
        local evo_addr = hp_addr - 0x10
        
        -- Đọc giá trị hiện tại của Level và Evo
        local check = gg.getValues({
            {address = evo_addr, flags = gg.TYPE_DWORD},
            {address = lvl_addr, flags = gg.TYPE_DWORD}
        })
        
        local evo_val = tonumber(check[1].value) or -1
        local lvl_val = tonumber(check[2].value) or -1
        
        -- CHỐT: Nếu Evo từ 0-3 và Level từ 1-10 thì chắc chắn đây là địa chỉ HP chuẩn
        if evo_val >= 0 and evo_val <= 3 and lvl_val >= 1 and lvl_val <= 10 then
            table.insert(edit, {address = evo_addr, flags = gg.TYPE_DWORD, value = 3})  -- Sửa Evo = 3
            table.insert(edit, {address = lvl_addr, flags = gg.TYPE_DWORD, value = 10}) -- Sửa Level = 10
            found = found + 1
        end
    end
    
    if found == 0 then
        gg.alert("❌ Đã quét " .. #results .. " địa chỉ nhưng không thấy cấu trúc Evo/Level nào hợp lệ.\n\nLưu ý: Mày phải đang đứng ở màn hình xem khủng long và search đúng số Máu.")
    else
        gg.setValues(edit)
        gg.addListItems(edit)
        gg.toast("✅ Đã tìm thấy và sửa " .. found .. " dòng thành Level 10, Evo 3!")
    end
end


------------------------------------------------------
-- KHỞI ĐỘNG
------------------------------------------------------
loadGroupsFromDatabase()

------------------------------------------------------
-- MAIN MENU
------------------------------------------------------
while true do
    if gg.isVisible() then
        gg.setVisible(false)
        local choice = gg.choice({
            "📋 Copy ID ",
            "🔁 Trao Đổi ",
            "💎 Tài Nguyên",
            "😆 Unlock Khủng Long",
            "⚔️ DinoHero",
            "🧩 Mảnh nâng cấp BOSS",
            "🆕 Tìm Khủng Long Mới ",
            "🌟 Cấp độ 1 > 40", 
            "🚪 Thoát"
        }, nil, "✨ By Phúc Tường Đẹp Trai V22")
        
        if choice == 9 then
            print("👋 Tạm biệt!")
            gg.processKill()
            break
        end
        
        if choice == 1 then showCopyIDMenu() end
        if choice == 2 then scriptTraoDoiMoi() end
        if choice == 3 then scriptTaiNguyen() end
        if choice == 4 then
            if not groupsLoaded then
                gg.toast("🔄 Đang tải danh sách từ database...")
                if not loadGroupsFromDatabase() then
                    gg.alert("❌ Không thể tải database, vui lòng kiểm tra kết nối Internet.")
                    return
                end
            end
            
            initUnlock()
            if #allPairs == 0 then 
                gg.alert("❌ Không tìm thấy cặp key-value!") 
            else
                while true do
                    local name = getDinoName(currentKey)
                    local m = {
                        "🔍 KEY HIỆN TẠI", "😀 " .. name,
                        "Key: " .. currentKey, "Số cặp: " .. #allPairs,
                        "━━━━━━━━━━━━━━━━━━━━",
                        "✏️ NHẬP KEY MỚI", "😀 CHỌN TỪ DANH SÁCH", "❌ THOÁT"
                    }
                    local c = gg.choice(m, nil, "🔧 UNLOCK KHỦNG LONG 🔧")
                    if not c or c == 8 then break end
                    local nk = nil
                    if c == 6 then
                        local inp = gg.prompt({"Nhập key mới:"}, {tostring(currentKey)}, {"number"})
                        if inp and inp[1] then nk = inp[1] end
                    end
                    if c == 7 then
                        local id = selectDinoFromGroups()
                        if id then nk = tonumber(id) end
                    end
                    if nk then
                        local count = 0
                        for _, p in ipairs(allPairs) do
                            p.key.value = nk; gg.setValues({p.key}); gg.addListItems({p.key})
                            count = count + 1
                        end
                        currentKey = nk
                        gg.toast("✅ Đã sửa " .. count .. " cặp thành " .. getDinoName(currentKey))
                    end
                end
            end
        end
        if choice == 5 then scriptDinoHero() end
        if choice == 6 then scriptManaNangCapBoss() end
        if choice == 7 then scriptQuetIDKhungLong() end
        
        -- GỌI HÀM SỬA CẤP ĐỘ KHI CHỌN MỤC 8 (ĐÃ THAY BẰNG SCRIPT LẺ)
        if choice == 8 then scriptSuaCapDo40() end 
    end
    gg.sleep(100)
end
