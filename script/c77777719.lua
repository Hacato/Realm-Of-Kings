local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.xyzbase(c,8,2)
 local tg,op=W.summon(LOCATION_GRAVE);W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,nil,id,tg,op,nil,nil,CATEGORY_SPECIAL_SUMMON)
 W.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_SPSUMMON_SUCCESS,nil,nil,{id,1},nil,function(e,tp) if Duel.Draw(tp,1,REASON_EFFECT)>0 then Duel.DiscardHand(1-tp,aux.TRUE,1,1,REASON_EFFECT|REASON_DISCARD) end end,function(e) return c:IsSummonType(SUMMON_TYPE_XYZ) end,nil,CATEGORY_DRAW|CATEGORY_HANDES)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,{id,2},function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_SZONE,LOCATION_SZONE)>0 or Duel.GetFieldGroupCount(tp,LOCATION_FZONE,LOCATION_FZONE)>0 end end,function(e,tp)
  local g=Duel.GetFieldGroup(tp,LOCATION_SZONE|LOCATION_FZONE,LOCATION_SZONE|LOCATION_FZONE)
  if Duel.Destroy(g,REASON_EFFECT)>0 and c:IsRelateToEffect(e) and W.pfree(tp)>0 then Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end
 end,function(e) return c:GetOverlayCount()>=2 end,function(e,tp,eg,ep,ev,re,r,rp,chk) local n=c:GetOverlayCount();if chk==0 then return n>=2 and c:CheckRemoveOverlayCard(tp,n,REASON_COST) end;c:RemoveOverlayCard(tp,n,n,REASON_COST) end,CATEGORY_DESTROY)
 W.pop(c,"ban",false,LOCATION_MZONE,false,nil,function() return c:GetOverlayCount()>=3 end,Cost.DetachFromSelf(1),{id,3})
 W.pop(c,"deck",false,LOCATION_ONFIELD,false,nil,function() return c:GetOverlayCount()>=4 end,Cost.DetachFromSelf(2),{id,4})
end
