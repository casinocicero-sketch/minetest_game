-- luacheck: max_line_length 200
-- Luanti API contract mock for offline behavior checks (not an engine test).
local M={nodes={},entities={},items={},tools={},commands={},crafts={},biomes={},decorations={},ores={}}
local mt={}
local store={}
local dnode,player,calls
function mt.get_translator()return function(s)return s end end
function mt.get_mod_storage()return {get_int=function(_,k)return store[k] or 0 end,set_int=function(_,k,v)store[k]=v end}end
function mt.get_mapgen_setting()return 'v7'end
local function named(kind) return function(name,def)assert(not M[kind][name]);M[kind][name]=def end end
mt.register_node=named('nodes');mt.register_entity=named('entities');mt.register_tool=named('tools');mt.register_craftitem=named('items');mt.register_chatcommand=named('commands')
local function list(kind)return function(d)M[kind][#M[kind]+1]=d end end
mt.register_craft=list('crafts');mt.register_ore=list('ores');mt.register_biome=list('biomes');mt.register_decoration=list('decorations')
function mt.register_on_craft(_) end
function mt.register_on_dignode(f)dnode=f end
function mt.register_on_joinplayer(f)end
function mt.after(n,f) end
function mt.chat_send_player(n,s) calls.message=s end
function mt.is_protected()return calls.protected end
function mt.record_protection_violation()calls.protection= calls.protection+1 end
function mt.get_objects_inside_radius()return calls.nearby end
function mt.get_connected_players()return {player} end
function mt.get_player_by_name(name)return name=='Tester' and player or nil end
function mt.get_node_or_nil()return {name='air'}end
function mt.is_creative_enabled()return false end
function mt.serialize(t) return tostring(t.hp) end
function mt.deserialize(s) return {hp=tonumber(s)} end
function mt.add_entity()calls.summoned=calls.summoned+1;return {} end
function mt.add_item(p,i) calls.loot=i end
_G.minetest=mt
_G.default={node_sound_dirt_defaults=function()return {} end,node_sound_stone_defaults=function()return {} end,node_sound_glass_defaults=function()return {} end}
_G.vector={distance=function(a,b)return math.sqrt((a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2)end}
local inventory={available=false}
function inventory:contains_item(_,name)return self.available and name=='ashen_frontier:ancient_seal' end
function inventory:remove_item(_,name) self.available=false;calls.consumed=calls.consumed+1 end
player={}
function player:get_player_name()return 'Tester'end
function player:get_inventory()return inventory end
function player:is_player()return true end
function player:get_pos()return {x=1,y=2,z=1} end
function player:get_hp()return 20 end
function player:punch()calls.attacks=calls.attacks+1 end
calls={summoned=0, consumed=0, attacks=0, protection=0, protected=false, nearby={}}
dofile(arg[1])
local A='ashen_frontier:'
assert(#M.biomes==2 and #M.ores==2 and #M.decorations==2)
assert(#M.crafts==6,'expected exactly six crafting recipes')
local g=M.entities[A..'guardian'];assert(g and g.initial_properties.static_save and g.initial_properties.hp_max==48)
local alt=M.nodes[A..'altar'];assert(alt)
local world={}
function world:get_hp()return self.hp end
function world:set_hp(v)self.hp=v end
function world:set_armor_groups(v)self.armor=v end
function world:set_acceleration(v)self.acc=v end
function world:get_pos()return {x=0,y=0,z=0}end
function world:get_velocity()return {x=0,y=0,z=0}end
function world:set_velocity(v)self.vel=v end
local spawned=setmetatable({object=setmetatable({hp=1},{__index=world})},{__index=g})
g.on_activate(spawned,'')
assert(spawned.object.hp==48 and spawned.object.acc.y < 0 and spawned.object.armor.fleshy==100)
spawned.object.hp=19
assert(g.get_staticdata(spawned)=='19')
g.on_activate(spawned,'19')
assert(spawned.object.hp==19,'boss HP should survive reload')
local success,text = M.commands.frontier.func('Tester')
assert(success and text:find('%[    %] 1%.'),'journal begins uncompleted')
dnode({}, {name=A..'ember_ore'}, player)
success,text=M.commands.frontier.func('Tester')
assert(success and text:find('%[DONE%] 1%.'),'mining completes first quest')
alt.on_rightclick({x=0,y=0,z=0},{},player, nil)
assert(calls.summoned==0,'no seal must prevent summon')
inventory.available=true
calls.protected=true
alt.on_rightclick({x=0,y=0,z=0},{},player,nil)
assert(calls.summoned==0 and calls.protection==1,'protected altar must prevent summon')
calls.protected=false
alt.on_rightclick({x=0,y=0,z=0},{},player,nil)
assert(calls.summoned==1 and calls.consumed==1,'one seal summons one guardian')
success,text=M.commands.frontier.func('Tester')
assert(success and text:find('%[DONE%] 2%.'),'summoning advances quest')
g.on_punch(spawned,player)
g.on_death(spawned,player)
assert(calls.loot==A..'guardian_core 2','death must drop two cores')
success,text=M.commands.frontier.func('Tester')
assert(success and text:find('%[DONE%] 3%.'),'kill must complete quest')
print('PASS: registration, quest lifecycle, altar protection, seal consumption, guardian HP persistence, loot')
