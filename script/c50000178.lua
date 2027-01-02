-- Splatfest
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD)
 e2:SetCode(EFFECT_UPDATE_ATTACK)
 e2:SetRange(LOCATION_FZONE)
 e2:SetTargetRange(LOCATION_MZONE,0)
 e2:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x708))
 e2:SetValue(function(e,c) return Duel.GetMatchingGroupCount(s.atkfilter,e:GetHandlerPlayer(),LOCATION_SZONE,0,nil)*200 end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_TOHAND+CATEGORY_EQUIP)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetRange(LOCATION_FZONE)
 e3:SetCountLimit(1,id)
 e3:SetTarget(s.target)
 e3:SetOperation(s.activate)
 c:RegisterEffect(e3)
end
function s.gear(c)
 return c:IsSetCard(0x709) and c:IsType(TYPE_SPELL) and c:IsType(TYPE_EQUIP)
end
function s.atkfilter(c)
 return c:IsFaceup() and s.gear(c)
end
function s.spfilter(c,code)
 return s.gear(c) and not c:IsCode(code)
end
function s.filter(c,tp)
 local ec=c:GetEquipTarget()
 return s.atkfilter(c) and c:IsAbleToHand() and ec and ec:IsFaceup()
  and not ec:GetEquipGroup():IsExists(s.gear,1,c)
  and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,c:GetCode())
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(tp) and s.filter(chkc,tp) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_SZONE,0,1,nil,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_SZONE,0,1,1,nil,tp)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,nil,1,tp,LOCATION_DECK)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local ec=tc:GetEquipTarget()
 local code=tc:GetCode()
 if not ec or Duel.SendtoHand(tc,nil,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_HAND) then return end
 Duel.ConfirmCards(1-tp,tc)
 if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or not ec:IsLocation(LOCATION_MZONE) or not ec:IsFaceup()
  or ec:GetEquipGroup():IsExists(s.gear,1,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 local sc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,code):GetFirst()
 if sc then Duel.Equip(tp,sc,ec) end
end
