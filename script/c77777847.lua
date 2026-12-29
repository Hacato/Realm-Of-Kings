--Mystic Fauna Cowl
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 local f=function(c) return m.mon(c) and not c:IsCode(id) end
 m.decktrigger(c,id,0,CATEGORY_SPECIAL_SUMMON,m.sptg(LOCATION_DECK,f),m.spop(LOCATION_DECK,f))
 m.reg(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SUMMON_SUCCESS,nil,0,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,nil,nil,nil,m.sptg(LOCATION_GRAVE,m.mon),m.spop(LOCATION_GRAVE,m.mon))
end
s.listed_series={0x40a}
