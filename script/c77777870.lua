--Psybernated Edge Demetra
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 p.contact(c,s.fusion,p.psychic)
 p.effect(c,3,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,LOCATION_PZONE,1,CATEGORY_TOHAND,EFFECT_FLAG_DELAY,p.fus_event,nil,s.thtg,s.thop)
 p.fusion_shared(c,id,0,1,4,false)
 local e=p.effect(c,nil,EFFECT_TYPE_SINGLE,EFFECT_INDESTRUCTABLE_EFFECT);e:SetValue(1)
 p.effect(c,2,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,{id,3},CATEGORY_REMOVE,EFFECT_FLAG_CARD_TARGET,nil,s.cost,s.rtg,s.rop)
end
function s.fusion(c) return p.mon(c) and c:IsType(TYPE_FUSION) end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(p.recoverfilter,tp,LOCATION_REMOVED,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_REMOVED)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectMatchingCard(tp,p.recoverfilter,tp,LOCATION_REMOVED,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsAbleToRemoveAsCost() end
 Duel.Remove(c,POS_FACEUP,REASON_COST)
 c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1)
end
function s.rtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() and chkc:IsAbleToRemove() end
 if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
function s.rop(e,tp)
 local c=e:GetHandler();local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) then Duel.Remove(tc,POS_FACEUP,REASON_EFFECT) end
 if c:IsLocation(LOCATION_REMOVED) and c:GetFlagEffect(id)>0 then
  local e1=Effect.CreateEffect(c);e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS);e1:SetCode(EVENT_PHASE|PHASE_END);e1:SetReset(RESET_PHASE|PHASE_END);e1:SetCountLimit(1);e1:SetLabelObject(c);e1:SetOperation(function(e,tp)
   local tc=e:GetLabelObject()
   if tc:IsLocation(LOCATION_REMOVED) and tc:GetFlagEffect(id)>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
  end);Duel.RegisterEffect(e1,tp)
 end
end
