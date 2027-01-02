local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 local tg,op=W.search(function(tc) return W.card(tc) and not tc:IsCode(id) end,LOCATION_DECK)
 W.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,id,tg,op,nil,nil,CATEGORY_TOHAND)
 local tg2,op2=W.summon(LOCATION_HAND);W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_GRAVE,nil,{id,1},tg2,op2,nil,Cost.SelfBanish,CATEGORY_SPECIAL_SUMMON)
end
