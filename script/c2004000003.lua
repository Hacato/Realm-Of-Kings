local s,id=GetID()
Duel.LoadScript("nemleria_custom.lua")
local N=NemleriaCustom
s.listed_series={N.SET}
s.listed_names={N.DREAM}
function s.initial_effect(c)
 N.creator(c,id,"destroy")
 local tg,op=N.search(N.spell,LOCATION_DECK)
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,2,{id,1},tg,function(e,tp) op(e,tp);N.lock(e,tp,N.pendlock) end,nil,N.banishcost(3),CATEGORY_TOHAND|CATEGORY_SEARCH)
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,3,{id,2},function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,N.DREAM),tp,LOCATION_EXTRA,0,2,nil) end
 end,function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT);local g=Duel.SelectMatchingCard(tp,aux.FaceupFilter(Card.IsCode,N.DREAM),tp,LOCATION_EXTRA,0,1,1,nil)
  local tc=g:GetFirst();if not tc then return end
  if tc:IsAbleToHand() and (not tc:IsAbleToDeck() or Duel.SelectOption(tp,aux.Stringid(id,4),aux.Stringid(id,5))==0) then Duel.SendtoHand(tc,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,tc) elseif tc:IsAbleToDeck() then Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
 end,nil,nil,CATEGORY_TOHAND|CATEGORY_TODECK)
end
