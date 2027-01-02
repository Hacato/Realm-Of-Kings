local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(aux.FaceupFilter(W.mon),tp,LOCATION_MZONE,0,1,nil) end end,function(e,tp)
 for tc in Duel.GetMatchingGroup(aux.FaceupFilter(W.mon),tp,LOCATION_MZONE,0,nil):Iter() do W.single(tc,EFFECT_UPDATE_ATTACK,800,nil,W.ENDRESET);W.single(tc,EFFECT_UPDATE_DEFENSE,800,nil,W.ENDRESET) end
 local tg,op=W.search(W.mon,LOCATION_EXTRA);if tg(e,tp,nil,nil,nil,nil,nil,nil,0) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then op(e,tp) end
 end,nil,nil,CATEGORY_ATKCHANGE|CATEGORY_TOHAND)
end
