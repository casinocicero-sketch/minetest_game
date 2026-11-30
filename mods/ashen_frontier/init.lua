-- Ashen Frontier v1.0 - original expansion for Minetest Game / Luanti.
-- Does not override existing default items or modify saved terrain.
local mt = minetest
local S = mt.get_translator('ashen_frontier')
local storage = mt.get_mod_storage()
local function item(name) return 'ashen_frontier:'..name end
local function player_name(p) return p and p:get_player_name() or '' end
local function key(player, stage) return 'quest:'..player_name(player)..':'..stage end
local function mark(player, stage)
  if not player then return end
  storage:set_int(key(player, stage), 1)
end
local function done(player, stage) return storage:get_int(key(player, stage)) == 1 end
local function tell(p, msg) mt.chat_send_player(player_name(p), '[Ashen Frontier] '..msg) end
local function protected(pos, player)
  local name = player_name(player)
  if mt.is_protected(pos, name) then
    mt.record_protection_violation(pos, name)
    return true
  end
  return false
end
local function texture(base, color)
  return base..'^[colorize:'..color..':115'
end
-- Cohesive existing-art texture treatment: no remote textures or binaries required.
mt.register_node(item('ash_soil'), {
  description = S('Ashen Soil'), tiles = {texture('default_dirt.png','#494047')},
  groups = {crumbly=3, soil=1}, sounds = default.node_sound_dirt_defaults(),
})
mt.register_node(item('ash_grass'), {
  description = S('Ashen Grass'),
  tiles = {texture('default_grass.png','#6B605C'), 'default_dirt.png',
     'default_dirt.png^('..texture('default_grass_side.png','#6B605C')..')'},
  drop = item('ash_soil'), groups = {crumbly=3, soil=1},
  sounds = default.node_sound_dirt_defaults(),
})
mt.register_node(item('basalt'), {
  description = S('Black Basalt'),
  tiles = {texture('default_stone.png','#25212D')},
  groups = {cracky=2, stone=1}, sounds = default.node_sound_stone_defaults(),
})
mt.register_node(item('basalt_brick'), {
  description = S('Carved Basalt Brick'),
  tiles = {texture('default_stonebrick.png','#2B2339')},
  groups = {cracky=2, stone=1}, sounds = default.node_sound_stone_defaults(),
})
mt.register_node(item('ember_ore'), {
  description = S('Emberstone Ore'),
  tiles = {texture('default_stone.png','#25212D')..'^default_mineral_mese.png^[colorize:#FF5722:120'},
  drop = item('ember_shard'), groups = {cracky=1, level=2},
  sounds = default.node_sound_stone_defaults(),
})
mt.register_craftitem(item('ember_shard'), {
  description = S('Ember Shard'), inventory_image = 'default_mese_crystal_fragment.png^[colorize:#FF5B17:130',
  on_use = function(stack, user)
    mark(user, 'ember')
    tell(user, 'Emberstone recovered. Check /frontier.')
    return stack
  end,
})
mt.register_craftitem(item('ancient_seal'), {
  description = S('Ancient Seal'), inventory_image = 'default_mese_crystal.png^[colorize:#F5A02D:95',
})
mt.register_craftitem(item('guardian_core'), {
  description = S('Guardian Core'), inventory_image = 'default_mese_crystal.png^[colorize:#6CB7FF:135',
})
mt.register_node(item('ember_lamp'), {
  description = S('Ember Lantern'),
  tiles = {'default_glass.png^default_mese_crystal.png^[colorize:#F56618:100'},
  drawtype = 'glasslike', paramtype = 'light', sunlight_propagates = true,
  light_source = 13, groups = {cracky=3, oddly_breakable_by_hand=3},
  sounds = default.node_sound_glass_defaults(),
})
mt.register_tool(item('ember_blade'), {
  description = S('Ember Blade'),
  inventory_image = 'default_tool_steelsword.png^[colorize:#F45D27:110',
  tool_capabilities = {
    full_punch_interval=0.85, max_drop_level=1,
    groupcaps={snappy={times={[1]=1.6,[2]=0.8,[3]=0.3},uses=35,maxlevel=2}},
    damage_groups={fleshy=7},
  }, sound={breaks='default_tool_breaks'},
})
mt.register_tool(item('warden_pick'), {
  description=S('Warden Pickaxe'),
  inventory_image='default_tool_mesepick.png^[colorize:#EC713F:90',
  tool_capabilities={full_punch_interval=0.9,max_drop_level=3,
    groupcaps={cracky={times={[1]=2.3,[2]=1.05,[3]=0.5},uses=32,maxlevel=3}},
    damage_groups={fleshy=4}},sound={breaks='default_tool_breaks'},
})
mt.register_craft({output=item('basalt_brick')..' 4',recipe={
  {item('basalt'),item('basalt')},{item('basalt'),item('basalt')},
}})
mt.register_craft({output=item('ember_lamp'),recipe={
  {'default:glass','default:glass','default:glass'},
  {'default:glass',item('ember_shard'),'default:glass'},
  {'default:steel_ingot','default:steel_ingot','default:steel_ingot'},
}})
mt.register_craft({output=item('ancient_seal'),recipe={
  {item('ember_shard'), 'default:mese_crystal',item('ember_shard')},
  {item('basalt_brick'),'default:gold_ingot',item('basalt_brick')},
  {'',item('ember_shard'),''},
}})
mt.register_craft({output=item('ember_blade'),recipe={
  {'',item('ember_shard'),''}, {'',item('ember_shard'),''},
  {'','default:steel_ingot',''},
}})
mt.register_craft({output=item('warden_pick'),recipe={
  {item('guardian_core'),item('guardian_core'),item('guardian_core')},
  {'','default:stick',''},{'','default:stick',''},
}})

-- Distinct biomes on newly generated terrain. Classic v6 does not support modern biome definitions.
if mt.get_mapgen_setting('mg_name') ~= 'v6' then
  mt.register_biome({name='ashen_frontier:wastes',
    node_top=item('ash_grass'),depth_top=1,node_filler=item('ash_soil'),depth_filler=3,
    node_stone=item('basalt'),node_riverbed='default:gravel',depth_riverbed=2,
    node_dungeon=item('basalt_brick'),y_min=5,y_max=240,heat_point=78,humidity_point=28,
  })
  mt.register_biome({name='ashen_frontier:highlands',
    node_top=item('basalt'),depth_top=1,node_filler=item('basalt'),depth_filler=3,
    node_stone=item('basalt'),node_dungeon=item('basalt_brick'),
    y_min=80,y_max=31000,heat_point=65,humidity_point=16,
  })
  mt.register_decoration({deco_type='simple',place_on={item('ash_grass')},
    sidelen=16,fill_ratio=0.06,biomes={'ashen_frontier:wastes'},
    y_min=5,y_max=240,decoration='default:dry_shrub',
  })
end
mt.register_ore({ore_type='scatter',ore=item('ember_ore'),wherein={item('basalt'),'default:stone'},
  clust_scarcity=12*12*12,clust_num_ores=4,clust_size=3,y_min=-31000,y_max=-24,
})
mt.register_ore({ore_type='scatter',ore=item('ember_ore'),wherein=item('basalt'),
  clust_scarcity=15*15*15,clust_num_ores=3,clust_size=3,y_min=5,y_max=31000,
})

-- Ancient ruins placed by mapgen schematic. Sparse and non-destructive in existing explored areas.
-- Schematic uses only vanilla blocks and expansion blocks (center altar is interactable).
local ruin = {size={x=9,y=6,z=9},data={}}
for y=0,5 do for z=0,8 do for x=0,8 do
  local node='air'
  if y==0 then node=item('basalt_brick')
  elseif y==1 or y==2 or y==3 then
    if (x==0 or x==8 or z==0 or z==8) and (x+z)%4~=1 then node=item('basalt_brick') end
    if x==4 and z==4 and y==1 then node=item('altar') end
  elseif y==4 and (x==0 or x==8) and (z==0 or z==8) then node=item('basalt_brick')
  end
  ruin.data[#ruin.data+1]={name=node,prob=255}
end end end
mt.register_decoration({deco_type='schematic',place_on={item('ash_grass')},
  sidelen=80,noise_params={offset=-0.001,scale=0.002,
  spread={x=300,y=300,z=300},seed=92941,octaves=2,persist=0.6},
  biomes={'ashen_frontier:wastes'},y_min=6,y_max=100,
  schematic=ruin,flags='place_center_x,place_center_z',rotation='random',
})

-- Manual altar can also be crafted to make the encounter accessible in old worlds.
local function guardian_exists(pos)
  for _, obj in ipairs(mt.get_objects_inside_radius(pos,18)) do
    local ent=obj:get_luaentity()
    if ent and ent.name==item('guardian') then return true end
  end
  return false
end
mt.register_node(item('altar'),{
  description=S('Ashen Altar'),
  tiles={texture('default_stonebrick.png','#7B3433')..'^default_mineral_mese.png'},
  groups={cracky=1,level=2},paramtype='light',light_source=5,
  sounds=default.node_sound_stone_defaults(),
  on_rightclick=function(pos,node,clicker,stack)
    if not clicker or protected(pos,clicker) then return stack end
    if guardian_exists(pos) then tell(clicker,'A guardian is already active nearby.');return stack end
    local inventory=clicker:get_inventory()
    if not inventory:contains_item('main',item('ancient_seal')) then
      tell(clicker,'Bring an Ancient Seal to summon the guardian.')
      return stack
    end
    local spawn={x=pos.x,y=pos.y+2,z=pos.z}
    local n=mt.get_node_or_nil(spawn)
    local n2=mt.get_node_or_nil({x=spawn.x,y=spawn.y+1,z=spawn.z})
    if not n or n.name~='air' or not n2 or n2.name~='air' then
      tell(clicker,'Clear space above the altar.');return stack
    end
    local obj=mt.add_entity(spawn,item('guardian'))
    if not obj then tell(clicker,'The ritual failed. Your seal was not consumed.');return stack end
    if not mt.is_creative_enabled(player_name(clicker)) then
      inventory:remove_item('main',item('ancient_seal'))
    end
    mark(clicker,'summoned')
    tell(clicker,'The Ashen Guardian awakens! Defeat it to claim a Guardian Core.')
    return stack
  end,
})
mt.register_craft({output=item('altar'),recipe={
  {item('basalt_brick'),item('ember_shard'),item('basalt_brick')},
  {item('basalt_brick'),'default:mese_crystal',item('basalt_brick')},
  {item('basalt_brick'),item('basalt_brick'),item('basalt_brick')},
}})

-- Self-contained enemy: chases the nearest nearby player and uses melee attacks.
mt.register_entity(item('guardian'),{
  initial_properties={physical=true,collide_with_objects=true,collisionbox={-0.55,0,-0.55,0.55,2.2,0.55},
    visual='cube',visual_size={x=1.35,y=2.2,z=1.35},
    textures={texture('default_stone.png','#792E30'),texture('default_stone.png','#792E30'),
      'default_mineral_mese.png^[colorize:#FF6A2F:125',texture('default_stone.png','#792E30'),
      texture('default_stone.png','#792E30'),texture('default_stone.png','#792E30')},
    makes_footstep_sound=true,static_save=true,hp_max=48,},
  hp=48, attack_elapsed=0, think_elapsed=0, target=nil,
  on_activate=function(self, staticdata)
    -- Persist guardian health when chunks unload or a single-player save is reloaded.
    local hp = self.hp
    if staticdata and staticdata ~= '' then
      local ok, saved = pcall(mt.deserialize, staticdata)
      if ok and type(saved) == 'table' and type(saved.hp) == 'number' then
        hp = math.max(1, math.min(self.hp, math.floor(saved.hp)))
      end
    end
    self.object:set_hp(hp)
    self.object:set_armor_groups({fleshy=100})
    self.object:set_acceleration({x=0,y=-9.81,z=0})
    self.attack_elapsed = 0
    self.think_elapsed = 0
  end,
  get_staticdata=function(self)
    return mt.serialize({hp=self.object:get_hp()})
  end,
  on_punch=function(self,puncher)
    if puncher and puncher:is_player() then self.last_attacker=player_name(puncher) end
  end,
  on_death=function(self, killer)
    -- Engine calls on_death when HP reaches zero; on_step is not guaranteed afterwards.
    local pos=self.object:get_pos()
    if pos then mt.add_item(pos,item('guardian_core')..' 2') end
    local victor
    if killer and killer:is_player() then
      victor=killer
    elseif self.last_attacker then
      victor=mt.get_player_by_name(self.last_attacker)
    end
    if victor then
      mark(victor,'guardian')
      tell(victor,'Guardian defeated! Collect its cores to craft a Warden Pickaxe.')
    end
  end,
  on_step=function(self,dtime)
    self.think_elapsed=self.think_elapsed+dtime
    self.attack_elapsed=self.attack_elapsed+dtime
    if self.think_elapsed<0.35 then return end
    self.think_elapsed=0
    local pos=self.object:get_pos()
    if not pos then return end
    local victim,dist=nil,16
    for _,p in ipairs(mt.get_connected_players()) do
      local pp=p:get_pos()
      if pp and p:get_hp()>0 then
        local d=vector.distance(pos,pp)
        if d<dist then victim=p;dist=d end
      end
    end
    local vel=self.object:get_velocity()
    if not victim then self.object:set_velocity({x=0,y=vel.y,z=0});return end
    local tp=victim:get_pos()
    if dist>2 then
      local dx=tp.x-pos.x;local dz=tp.z-pos.z
      local len=math.sqrt(dx*dx+dz*dz)
      if len>0 then self.object:set_velocity({x=dx/len*2.3,y=vel.y,z=dz/len*2.3}) end
    else
      self.object:set_velocity({x=0,y=vel.y,z=0})
      if self.attack_elapsed>=1.5 then
        self.attack_elapsed=0
        victim:punch(self.object,1.0,{full_punch_interval=1.5,damage_groups={fleshy=4}},nil)
      end
    end
  end,
})

local function journal(player)
  local steps={
    {'ember','Collect Emberstone from deep below y=-24, or from Ashen Frontier basalt.'},
    {'summoned','Craft an Ancient Seal and summon a guardian at an Ashen Altar.'},
    {'guardian','Defeat the guardian and recover its core.'},
  }
  local msg={'ASHEN FRONTIER - QUEST JOURNAL','New Ashen Wastes and Ashen Highlands form in unexplored terrain.'}
  for i,s in ipairs(steps) do
    local completed=done(player,s[1])
    msg[#msg+1]=(completed and '[DONE] ' or '[    ] ')..i..'. '..s[2]
  end
  msg[#msg+1]='Craft the Ember Blade, Ember Lantern, and eventually the Warden Pickaxe.'
  return table.concat(msg,'\n')
end
mt.register_chatcommand('frontier',{description='Show Ashen Frontier progress and objectives',
  func=function(name)
    local p=mt.get_player_by_name(name)
    if not p then return false,'Player not connected' end
    return true,journal(p)
  end,
})
mt.register_on_craft(function(itemstack,player)
  if player and itemstack:get_name()==item('ancient_seal') then mark(player,'ember') end
end)
mt.register_on_dignode(function(pos,oldnode,digger)
  if digger and oldnode.name==item('ember_ore') then mark(digger,'ember') end
end)
mt.register_on_joinplayer(function(p)
  mt.after(3,function()
    if p and p:is_player() then tell(p,'Ashen Frontier is active. Type /frontier for the quest journal.') end
  end)
end)
