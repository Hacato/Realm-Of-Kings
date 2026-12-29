--Mystic Fauna Monkeagle
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.syn(c,nil)
 local f=function(c) return m.mon(c) and c:IsType(TYPE_SYNCHRO|TYPE_XYZ) end
 m.reg(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,0,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,{1,id},m.syncon,nil,m.sptg(LOCATION_GRAVE,f),m.spop(LOCATION_GRAVE,f))
 m.field(c,EFFECT_CANNOT_BE_BATTLE_TARGET,LOCATION_MZONE,LOCATION_MZONE,0,function(e,c) return c~=e:GetHandler() and m.face(c) end,aux.imval1)
 m.single(c,EFFECT_INDESTRUCTABLE_BATTLE,1,LOCATION_MZONE)
end
s.listed_series={0x40a}
