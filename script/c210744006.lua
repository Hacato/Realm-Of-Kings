--Guardian Sword of Sealing
local s,id=GetID()
s.listed_series={SET_GUARDIAN}
function s.initial_effect(c)
 aux.AddEquipProcedure(c,nil,nil,nil,s.cost)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_EQUIP) e:SetCode(EFFECT_SET_BASE_ATTACK)
 e:SetCondition(s.guardian) e:SetValue(function(e,c) return math.max(0,c:GetTextAttack())*2 end)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_EQUIP) e2:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
 e2:SetCondition(s.guardian) c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EFFECT_CANNOT_ATTACK) e3:SetCondition(s.other) c:RegisterEffect(e3)
 local e4=e3:Clone()
 e4:SetCode(EFFECT_DISABLE) c:RegisterEffect(e4)
 local e5=e3:Clone()
 e5:SetCode(EFFECT_DISABLE_EFFECT) c:RegisterEffect(e5)
 local e6=Effect.CreateEffect(c)
 e6:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O) e6:SetCode(EVENT_TO_GRAVE)
 e6:SetCategory(CATEGORY_EQUIP) e6:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY)
 e6:SetCondition(s.eqcon) e6:SetTarget(s.eqtg) e6:SetOperation(s.eqop)
 c:RegisterEffect(e6)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,c)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.guardian(e)
 local c=e:GetHandler():GetEquipTarget()
 return c and c:IsSetCard(SET_GUARDIAN)
end
function s.other(e)
 local c=e:GetHandler():GetEquipTarget()
 return c and not c:IsSetCard(SET_GUARDIAN)
end
function s.eqcon(e)
 local c=e:GetHandler();local tc=c:GetPreviousEquipTarget()
 return c:IsReason(REASON_LOST_TARGET) and tc and tc:IsReason(REASON_DESTROY)
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsFaceup() and chkc:IsSetCard(SET_GUARDIAN) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingTarget(aux.FaceupFilter(Card.IsSetCard,SET_GUARDIAN),tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 Duel.SelectTarget(tp,aux.FaceupFilter(Card.IsSetCard,SET_GUARDIAN),tp,LOCATION_MZONE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
function s.eqop(e,tp)
 local c=e:GetHandler(); local tc=Duel.GetFirstTarget()
 if c:IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsSetCard(SET_GUARDIAN) and tc:IsControler(tp) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then Duel.Equip(tp,c,tc) end
end
