local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.warriorequip(c)
 local function f(tc) return (R.mon(tc) or R.arm(tc)) and tc:IsAbleToGrave() end
 R.onSummon(c,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_DECK,0,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
 end,function(e,tp) Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE);local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil);if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end end,CATEGORY_TOGRAVE)
end
