local s,id=GetID()
Duel.LoadScript("custompack_final.lua")
local F=CustomPackFinal
s.listed_series={F.MAG};s.pendulum_level=7
function s.initial_effect(c)
 Xyz.AddProcedure(c,function(tc) return tc:IsRace(RACE_SPELLCASTER) end,7,2);c:EnableReviveLimit();Pendulum.AddProcedure(c,false)
 local f=function(tc) return tc:IsFaceup() and F.dark(tc) end
 F.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,0,true,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and f(chkc) end
  if chk==0 then return Duel.IsExistingTarget(f,tp,LOCATION_MZONE,0,1,nil) end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP);Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,1,1,nil)
 end,function(e,tp)
  local tc=Duel.GetFirstTarget();if not tc or not tc:IsRelateToEffect(e) then return end
  local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(EFFECT_PIERCE);ef:SetReset(F.RESET|RESET_PHASE|PHASE_END);tc:RegisterEffect(ef);if c:IsRelateToEffect(e) then Duel.Destroy(c,REASON_EFFECT) end
 end,nil,nil,CATEGORY_DESTROY,EFFECT_FLAG_CARD_TARGET)
 local sf=function(tc,e,tp) return F.dark(tc) and F.level47(tc) and (not tc:IsLocation(LOCATION_EXTRA) or tc:IsFaceup()) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 F.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,true,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(sf),tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,nil,e,tp) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE|LOCATION_EXTRA)
 end,function(e,tp)
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(sf),tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,1,nil,e,tp);if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 end,nil,Cost.DetachFromSelf(1),CATEGORY_SPECIAL_SUMMON)
 local pf=function(tc) return tc:IsSetCard(F.MAG) and tc:IsType(TYPE_PENDULUM) and not tc:IsForbidden() end
 F.effect(c,EFFECT_TYPE_QUICK_O,EVENT_CHAINING,LOCATION_MZONE,2,true,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsChainDisablable(ev) end
  Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
 end,function(e,tp,eg,ep,ev)
  if Duel.NegateEffect(ev) and F.pfree(tp) and Duel.IsExistingMatchingCard(pf,tp,LOCATION_DECK,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then Duel.BreakEffect();Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD);local tc=Duel.SelectMatchingCard(tp,pf,tp,LOCATION_DECK,0,1,1,nil):GetFirst();if tc then Duel.MoveToField(tc,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end end
 end,function(e,tp,eg,ep,ev,re,r,rp) return Duel.IsTurnPlayer(1-tp) and re:IsMonsterEffect() end,Cost.DetachFromSelf(1),CATEGORY_DISABLE)
 F.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_DESTROYED,nil,4,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return F.pfree(tp) and not c:IsForbidden() end end,function(e,tp) if c:IsRelateToEffect(e) and F.pfree(tp) then Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end end,function() return c:IsPreviousLocation(LOCATION_MZONE) end,nil,nil,EFFECT_FLAG_DELAY)
end
