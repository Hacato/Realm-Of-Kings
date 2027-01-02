local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.pendulum(c)
 W.pendprotect(c)
 W.single(c,EFFECT_DIRECT_ATTACK,1)
 W.mat(c,function(rc) local tg,op=W.search(W.card,LOCATION_DECK);W.grant(rc,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,{id,0},tg,op,nil,Cost.DetachFromSelf(2),CATEGORY_TOHAND) end)
end
