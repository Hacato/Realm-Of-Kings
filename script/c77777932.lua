local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.rankspellproc(c,id,1,false,false,true,function(e,tp) local f=function(tc) return W.rankspell(tc) and not tc:IsCode(id) end;local tg,op=W.search(f,LOCATION_DECK|LOCATION_GRAVE);if tg(e,tp,nil,nil,nil,nil,nil,nil,0) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then op(e,tp) end end)
end
