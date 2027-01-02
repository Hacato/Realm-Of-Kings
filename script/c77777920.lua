local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.weapon(c)
 R.equipstat(c,EFFECT_UPDATE_ATTACK,500);R.equipstat(c,EFFECT_UPDATE_DEFENSE,700)
 local function f(tc,ev,orig) return tc~=orig and tc:IsFaceup() and R.attached(tc) and Duel.CheckChainTarget(ev,tc) end
 R.effect(c,EFFECT_TYPE_QUICK_O,EVENT_CHAINING,LOCATION_SZONE,1,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS);local orig=g and g:GetFirst()
  if chk==0 then return g and #g==1 and orig:IsControler(tp) and Duel.IsExistingMatchingCard(f,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,ev,orig) end
 end,function(e,tp,eg,ep,ev,re,r,rp)
  if not c:IsRelateToEffect(e) then return end
  local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS);local orig=g and g:GetFirst();if not orig then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);local sg=Duel.SelectMatchingCard(tp,f,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,ev,orig);if #sg>0 then Duel.ChangeTargetCard(ev,sg) end
 end,function(e,tp,eg,ep,ev,re) return re and re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) end)
end
