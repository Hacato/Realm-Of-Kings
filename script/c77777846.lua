--Mystic Fauna Ferret
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.decktrigger(c,id,0,CATEGORY_SPECIAL_SUMMON,m.selftg,m.selfop)
 m.handproc(c,{id,1},LOCATION_HAND,function(e,tp) return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0 end)
end
s.listed_series={0x40a}
