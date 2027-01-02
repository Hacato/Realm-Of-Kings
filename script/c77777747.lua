local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 local e=N.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(aux.FaceupFilter(N.rit),tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,1,nil) end
 end,function(e,tp)
  local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,nil)
  local ct=Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
  if ct>0 and Duel.Recover(tp,ct*300,REASON_EFFECT)>0 then
   local tg,op=N.search(N.rspell,LOCATION_GRAVE);if tg(e,tp,nil,nil,nil,nil,nil,nil,0) then op(e,tp) end
  end
 end,nil,nil,CATEGORY_TODECK|CATEGORY_RECOVER|CATEGORY_TOHAND)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
end
