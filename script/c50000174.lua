-- Splat Gear - Inkbrush
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCategory(CATEGORY_EQUIP)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
 e1:SetTarget(s.eqtg)
 e1:SetOperation(s.eqop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_EQUIP_LIMIT)
 e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e2:SetValue(function(e,c) return s.filter(c,e:GetHandler()) end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_EQUIP)
 e3:SetCode(EFFECT_DESTROY_SUBSTITUTE)
 e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
 e3:SetValue(function(e,re,r,rp) return (r&(REASON_BATTLE|REASON_EFFECT))~=0 and rp==1-e:GetHandlerPlayer() end)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,0))
 e4:SetCategory(CATEGORY_REMOVE+CATEGORY_ATKCHANGE)
 e4:SetType(EFFECT_TYPE_QUICK_O)
 e4:SetCode(EVENT_FREE_CHAIN)
 e4:SetRange(LOCATION_SZONE)
 e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e4:SetCountLimit(1,id)
 e4:SetCondition(function(e) return e:GetHandler():GetEquipTarget()~=nil end)
 e4:SetTarget(s.rmtg)
 e4:SetOperation(s.rmop)
 c:RegisterEffect(e4)
end
function s.gear(c)
 return c:IsSetCard(0x709) and c:IsType(TYPE_EQUIP) and c:IsType(TYPE_SPELL)
end
function s.filter(c,ec)
 return c:IsFaceup() and c:IsMonster() and not c:GetEquipGroup():IsExists(s.gear,1,ec)
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local c=e:GetHandler()
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc,c) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,c)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,c,1,0,0)
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and s.filter(tc,c) then Duel.Equip(tp,c,tc) end
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and chkc:IsAbleToRemove() end
 if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not tc:IsRelateToEffect(e) then return end
 if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0 then
  local ec=c:GetEquipTarget()
  if not ec then return end
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_UPDATE_ATTACK)
  e1:SetValue(400)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
  ec:RegisterEffect(e1)
 end
end
