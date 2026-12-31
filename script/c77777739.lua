local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 N.whole(c)
 local tg,op=N.search(function(tc) return N.mon(tc) and not tc:IsRitualMonster() end,LOCATION_DECK)
 N.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_REMOVE,nil,nil,nil,tg,op,nil,nil,CATEGORY_TOHAND|CATEGORY_SEARCH,EFFECT_FLAG_DELAY)
 N.material(c,id,function(rc) N.immune(rc,TYPE_TRAP);N.standby(rc,EFFECT_UPDATE_ATTACK) end)
end
