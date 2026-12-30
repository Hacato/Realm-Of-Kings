--Water Body
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetTarget(s.target)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD)
 e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 e2:SetRange(LOCATION_SZONE)
 e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
 e2:SetTarget(function(e,c) return e:GetHandler():GetCardTarget():IsContains(c) end)
 e2:SetValue(1)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_NEGATE)
 e3:SetType(EFFECT_TYPE_QUICK_F)
 e3:SetCode(EVENT_CHAINING)
 e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
 e3:SetRange(LOCATION_SZONE)
 e3:SetCountLimit(1)
 e3:SetCondition(s.negcon)
 e3:SetTarget(s.negtg)
 e3:SetOperation(s.negop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
 e4:SetCode(EVENT_LEAVE_FIELD)
 e4:SetRange(LOCATION_SZONE)
 e4:SetCondition(s.descon)
 e4:SetOperation(function(e) Duel.Destroy(e:GetHandler(),REASON_EFFECT) end)
 c:RegisterEffect(e4)
end
function s.filter(c)
 return c:IsFaceup() and c:IsType(TYPE_LINK) and c:IsAttribute(ATTRIBUTE_WATER)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if c:IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then c:SetCardTarget(tc)
 elseif c:IsRelateToEffect(e) then Duel.Destroy(c,REASON_EFFECT) end
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 if rp~=1-tp or not Duel.IsChainNegatable(ev) or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
 local tc=e:GetHandler():GetFirstCardTarget()
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 return tc and g and g:IsContains(tc)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
 if e:GetHandler():IsRelateToEffect(e) then Duel.NegateActivation(ev) end
end
function s.descon(e,tp,eg,ep,ev,re,r,rp)
 local tc=e:GetHandler():GetFirstCardTarget()
 return tc and eg:IsContains(tc)
end
