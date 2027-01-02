local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.rankspellproc(c,id,-2,true,false,false,function(e,tp,tc) W.single(tc,EFFECT_UPDATE_ATTACK,200,nil,W.RESET);W.single(tc,EFFECT_UPDATE_DEFENSE,200,nil,W.RESET) end)
end
