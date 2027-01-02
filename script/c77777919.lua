local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.weapon(c)
 R.equipstat(c,EFFECT_UPDATE_ATTACK,500)
 R.equipstat(c,EFFECT_DIRECT_ATTACK,1,function(e) local tc=c:GetEquipTarget();local g=c:GetColumnGroup();return tc and g:IsContains(tc) and #g==1 end)
 R.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_SZONE,1,true,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return #c:GetColumnGroup()>0 end
 end,function(e,tp)
  if not c:IsRelateToEffect(e) then return end;local g=c:GetColumnGroup();if #g>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY);Duel.Destroy(g:Select(tp,1,1,nil),REASON_EFFECT) end
 end,nil,nil,CATEGORY_DESTROY)
end
