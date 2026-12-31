local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.rankspellproc(c,id,1,false,false,true,function(e,tp,tc,eg,ep,ev,re,r,rp) local tg,op=W.summon(LOCATION_GRAVE);if tg(e,tp,eg,ep,ev,re,r,rp,0) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then op(e,tp) end end)
end
