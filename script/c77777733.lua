local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 N.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_BATTLE_DAMAGE,LOCATION_HAND,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return ep==tp and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 end,function(e,tp)
  if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
   local es=Effect.CreateEffect(c);es:SetType(EFFECT_TYPE_FIELD);es:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON);es:SetProperty(EFFECT_FLAG_PLAYER_TARGET);es:SetTargetRange(1,0);es:SetTarget(function(e,tc) return not N.mon(tc) end);es:SetReset(RESET_PHASE|PHASE_END);Duel.RegisterEffect(es,tp)
  end
 end,nil,nil,CATEGORY_SPECIAL_SUMMON):SetDescription(aux.Stringid(id,1))
 N.material(c,id,function(rc)
  N.grant(rc,EFFECT_TYPE_IGNITION,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
   if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsAbleToGrave() end
   if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToGrave,tp,0,LOCATION_MZONE,1,nil) end
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE);local g=Duel.SelectTarget(tp,Card.IsAbleToGrave,tp,0,LOCATION_MZONE,1,1,nil);Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
  end,function(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) then Duel.SendtoGrave(tc,REASON_EFFECT) end end,nil,id,1,EFFECT_FLAG_CARD_TARGET,CATEGORY_TOGRAVE):SetDescription(aux.Stringid(id,0))
 end)
end
