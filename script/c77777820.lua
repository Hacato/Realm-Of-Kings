local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 local function f(tc) return tc:IsFaceup() and R.arm(tc) end
 local e=R.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,0,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_SZONE,0,1,nil) and Duel.IsPlayerCanDraw(tp,1) end
 end,function(e,tp)
  local g=Duel.GetMatchingGroup(f,tp,LOCATION_SZONE,0,nil);local ct=Duel.Destroy(g,REASON_EFFECT)
  if ct>0 then Duel.Draw(tp,ct,REASON_EFFECT) end
 end,nil,nil,CATEGORY_DESTROY|CATEGORY_DRAW)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
end
