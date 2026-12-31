local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.rankspellproc(c,id,1,false,false,true,function(e,tp) local f=function(tc) return tc:IsFaceup() and tc:IsCanTurnSet() end;if Duel.IsExistingMatchingCard(f,tp,0,LOCATION_MZONE,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE);Duel.ChangePosition(Duel.SelectMatchingCard(tp,f,tp,0,LOCATION_MZONE,1,1,nil),POS_FACEDOWN_DEFENSE) end end)
end
