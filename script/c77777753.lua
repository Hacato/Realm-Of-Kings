local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 N.ritualspell(c,id,true,false,false)
 local tg,op=N.search(N.mon,LOCATION_DECK)
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,id,0,tg,op,nil,Cost.SelfBanish,CATEGORY_TOHAND|CATEGORY_SEARCH):SetDescription(aux.Stringid(id,1))
end
