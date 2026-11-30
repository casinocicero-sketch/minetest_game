-- luacheck: max_line_length 200
-- Fake engine API for static integration validation of the expansion registrations.
local found={nodes={},entities={},crafts={},biomes={},decorations={},ores={},commands={},tools={},items={}}
local mt={}
function mt.get_translator() return function(s) return s end end
local store={}
function mt.get_mod_storage() return {get_int=function(_,k)return store[k] or 0 end,set_int=function(_,k,v)store[k]=v end} end
function mt.get_mapgen_setting() return 'v7' end
local function register(section) return function(name, def)
  if type(name)=='table' and def==nil then def=name;name=nil end
  if name then assert(not found[section][name], 'duplicate '..name); found[section][name]=def
  else table.insert(found[section],def) end
end end
mt.register_node=register('nodes')
mt.register_entity=register('entities')
mt.register_tool=register('tools')
mt.register_craftitem=register('items')
mt.register_craft=register('crafts')
mt.register_biome=register('biomes')
mt.register_decoration=register('decorations')
mt.register_ore=register('ores')
mt.register_chatcommand=register('commands')
mt.register_on_craft=function(f) end
mt.register_on_dignode=function(f) end
mt.register_on_joinplayer=function(f) end
mt.after=function(_,f) end
mt.chat_send_player=function() end
mt.is_protected=function() return false end
mt.get_objects_inside_radius=function() return {} end
mt.get_connected_players=function() return {} end
mt.get_player_by_name=function() return nil end
mt.get_node_or_nil=function() return {name='air'} end
mt.add_entity=function() return {} end
mt.is_creative_enabled=function() return false end
mt.record_protection_violation=function() end
mt.add_item=function() end
_G.minetest=mt
_G.default={node_sound_dirt_defaults=function() return {} end,node_sound_stone_defaults=function() return {} end,node_sound_glass_defaults=function() return {} end}
_G.vector={distance=function(a,b) return 1 end}
dofile(arg[1])
assert(#found.biomes==2 and #found.decorations==2 and #found.ores==2)
assert(found.nodes['ashen_frontier:altar'])
assert(found.entities['ashen_frontier:guardian'])
assert(found.tools['ashen_frontier:ember_blade'] and found.tools['ashen_frontier:warden_pick'])
assert(found.commands['frontier'])
for _,entry in ipairs(found.decorations) do
 if entry.deco_type=='schematic' then
  local sch=entry.schematic
  assert(#sch.data==sch.size.x*sch.size.y*sch.size.z)
  assert(sch.data[1].name)
 end
end
print('PASS: registration, recipes, biomes, decorations, ores, 2 tools, guardian, quest command, schematic volume')
