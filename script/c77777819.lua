local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 c:EnableReviveLimit();Xyz.AddProcedure(c,R.mon,4,3)
 R.commander(c,SUMMON_TYPE_XYZ);R.swap(c,true)
 R.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,true,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsType,TYPE_EQUIP),tp,LOCATION_SZONE,LOCATION_SZONE,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,0,LOCATION_ONFIELD)
 end,function(e,tp)
  local g=Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsType,TYPE_EQUIP),tp,LOCATION_SZONE,LOCATION_SZONE,nil)
  local ct=Duel.Destroy(g,REASON_EFFECT)
  if ct>0 then
   local g2=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
   if #g2>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY);local sg=g2:Select(tp,1,math.min(ct,#g2),nil);Duel.Destroy(sg,REASON_EFFECT) end
   local tg,op=R.search(R.arm,LOCATION_DECK);if tg(e,tp,nil,nil,nil,nil,nil,nil,0) then op(e,tp) end
  end
 end,nil,Cost.DetachFromSelf(1),CATEGORY_DESTROY|CATEGORY_TOHAND)
end
