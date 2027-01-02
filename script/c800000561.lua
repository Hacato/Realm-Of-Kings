--Chemicalize Despise
--Original source supplied by Leshun; TCG implementation by Maren Vale
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_ATTACK_ANNOUNCE)
 e:SetCategory(CATEGORY_NEGATE|CATEGORY_DESTROY)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(function(e,tp) return Duel.GetAttacker():IsControler(1-tp) end)
 e:SetOperation(function(e,tp)
  local a=Duel.GetAttacker()
  if a and Duel.NegateAttack() then Duel.Destroy(a,REASON_EFFECT) end
 end)
 c:RegisterEffect(e)
 local e2=e:Clone()
 e2:SetCode(EVENT_CHAINING)
 e2:SetCondition(s.negcon)
 e2:SetTarget(s.negtg)
 e2:SetOperation(s.negop)
 c:RegisterEffect(e2)
end
s.listed_series={0x1a05}
function s.tar(c,tp) return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsAttribute(ATTRIBUTE_FIRE) end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 return rp==1-tp and re:IsMonsterEffect() and re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) and Duel.IsChainNegatable(ev) and g and g:IsExists(s.tar,1,nil,tp)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
 local c=re:GetHandler()
 if c:IsRelateToEffect(re) then Duel.SetOperationInfo(0,CATEGORY_DESTROY,c,1,0,0) end
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then Duel.Destroy(re:GetHandler(),REASON_EFFECT) end
end
