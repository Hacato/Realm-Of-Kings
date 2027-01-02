local s,id=GetID()
Duel.LoadScript("rose_custom.lua")
local R=RoseCustom
s.listed_series={R.SET,R.DRAGON};s.listed_names={R.TOKEN}
function s.initial_effect(c)
 local df=function(tc) return tc:IsDiscardable(REASON_EFFECT|REASON_DISCARD) end
 local sf=function(tc) return R.rose(tc) and tc:IsAbleToHand() end
 local e=R.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,0,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return R.tokenok(tp) and Duel.IsExistingMatchingCard(df,tp,LOCATION_HAND,0,1,c) and Duel.IsExistingMatchingCard(sf,tp,LOCATION_DECK,0,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0);Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 end,function(e,tp)
  if not R.token(tp) then return end
  if Duel.DiscardHand(tp,df,1,1,REASON_EFFECT|REASON_DISCARD)==0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectMatchingCard(tp,sf,tp,LOCATION_DECK,0,1,1,nil);if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
 end,nil,nil,CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND);e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
end
