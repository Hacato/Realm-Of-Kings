local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 local function f(tc) return R.arm(tc) and tc:IsAbleToDeck() end
 R.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,0,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_HAND,0,1,nil) and Duel.IsPlayerCanDraw(tp,1) end
 end,function(e,tp)
  local g=Duel.GetMatchingGroup(f,tp,LOCATION_HAND,0,nil);if #g==0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK);local sg=g:Select(tp,1,#g,nil);local ct=Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
  if ct>0 then Duel.Draw(tp,ct+1,REASON_EFFECT) end
 end,nil,nil,CATEGORY_TODECK|CATEGORY_DRAW)
end
