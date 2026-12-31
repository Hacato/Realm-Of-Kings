local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.rankspellproc(c,id,1,false,false,true,function(e,tp,tc) if c:IsRelateToEffect(e) then c:CancelToGrave();Duel.Overlay(tc,c) end end)
end
