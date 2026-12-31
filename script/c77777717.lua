local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.xyzbase(c,5,3,aux.FilterBoolFunctionEx(Card.IsRace,RACE_SPELLCASTER));W.place(c)
 local function f(x) return W.pend(x) and not x:IsForbidden() end
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,nil,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return #W.pzones(tp)-1>0 and Duel.IsExistingMatchingCard(f,tp,LOCATION_DECK,0,1,nil) end
 end,function(e,tp) if not c:IsRelateToEffect(e) then return end;local g=W.pzones(tp)-c;if #g>0 and Duel.Destroy(g,REASON_EFFECT)>0 and W.pfree(tp)>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD);local tc=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil):GetFirst();if tc then Duel.MoveToField(tc,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end end end,nil,nil,CATEGORY_DESTROY)
 W.single(c,EFFECT_ATTACK_ALL,function(e,tc) return tc:IsSummonType(SUMMON_TYPE_SPECIAL) and 1 or 0 end)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 end end,function(e,tp) if Duel.Damage(1-tp,500,REASON_EFFECT)>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY);local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil);if #g>0 then Duel.Destroy(g,REASON_EFFECT) end end end,nil,Cost.DetachFromSelf(1),CATEGORY_DAMAGE|CATEGORY_DESTROY)
end
