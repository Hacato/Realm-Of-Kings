local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 local f=function(tc) return W.pend(tc) and not tc:IsForbidden() end
 local e=W.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return W.pzones(tp):IsExists(W.card,1,nil) and Duel.IsExistingMatchingCard(f,tp,LOCATION_DECK,0,2,nil) end end,function(e,tp)
 local g=W.pzones(tp):Filter(W.card,nil);if #g==0 then return end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 if Duel.Destroy(g:Select(tp,1,1,nil),REASON_EFFECT)>0 and W.pfree(tp)>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD);local tc=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil):GetFirst();if tc and Duel.MoveToField(tc,tp,tp,LOCATION_PZONE,POS_FACEUP,true) then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT);local sg=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil);if #sg>0 then Duel.SendtoExtraP(sg,tp,REASON_EFFECT) end end end end,nil,nil,CATEGORY_DESTROY)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
end
