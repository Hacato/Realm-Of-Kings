local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 N.activation(c);N.countercard(c)
 N.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,EVENT_CHAIN_SOLVED,LOCATION_SZONE,nil,nil,nil,function(e,tp,eg,ep,ev,re)
  if re and re:GetHandler():IsSetCard(N.SET) and not re:GetHandler():IsCode(id) then c:AddCounter(N.COUNTER,1) end
 end)
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(function(tc) return tc:IsFaceup() and N.card(tc) and tc:IsAbleToDeck() end,tp,LOCATION_REMOVED,0,1,nil) end
 end,function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK);local g=Duel.SelectMatchingCard(tp,function(tc) return tc:IsFaceup() and N.card(tc) and tc:IsAbleToDeck() end,tp,LOCATION_REMOVED,0,1,1,nil);if #g>0 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
 end,nil,N.countercost(2),CATEGORY_TODECK):SetDescription(aux.Stringid(id,2))
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 end end,function(e,tp) Duel.Destroy(Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD),REASON_EFFECT) end,nil,N.countercost(25),CATEGORY_DESTROY):SetDescription(aux.Stringid(id,3))
end
