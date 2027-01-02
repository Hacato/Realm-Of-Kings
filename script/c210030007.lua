--Judgment of Apophis
local s,id=GetID()
local APOPHIS=0x1c2
local TEMPLE=29762407
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_NEGATE|CATEGORY_DESTROY)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_CHAINING)
 e1:SetCondition(s.condition)
 e1:SetTarget(s.target)
 e1:SetOperation(s.activate)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_DESTROY)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
 e2:SetCode(EVENT_TO_GRAVE)
 e2:SetCountLimit(1,id)
 e2:SetCondition(s.con)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
s.listed_names={TEMPLE}
s.listed_series={APOPHIS}
function s.ffilter(c) return c:IsFaceup() and c:IsCode(TEMPLE) end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
 return rp==1-tp and Duel.IsExistingMatchingCard(s.ffilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
  and Duel.IsChainNegatable(ev) and (re:IsMonsterEffect() or re:IsHasType(EFFECT_TYPE_ACTIVATE))
end
function s.cfilter(c) return c:IsTrap() and c:IsDiscardable() end
function s.can(e,tp)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsPlayerCanSpecialSummonMonster(tp,id,APOPHIS,TYPE_MONSTER|TYPE_EFFECT,2500,0,6,RACE_FIEND,ATTRIBUTE_DARK)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.can(e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
 if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
  Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
 end
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not s.can(e,tp) then return end
 c:AddMonsterAttribute(TYPE_TRAP|TYPE_EFFECT)
 local ok=Duel.SpecialSummonStep(c,0,tp,tp,true,false,POS_FACEUP)
 c:AddMonsterAttributeComplete()
 if ok then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_FIELD)
  e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
  e1:SetCode(EFFECT_CANNOT_ACTIVATE)
  e1:SetRange(LOCATION_MZONE)
  e1:SetTargetRange(1,1)
  e1:SetValue(s.aclimit)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  c:RegisterEffect(e1,true)
 end
 Duel.SpecialSummonComplete()
 if not ok then return end
 local tc=re:GetHandler()
 if Duel.NegateActivation(ev) and tc:IsRelateToEffect(re) and Duel.Destroy(tc,REASON_EFFECT)>0
  and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,nil)
  and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  if Duel.DiscardHand(tp,s.cfilter,1,1,REASON_EFFECT|REASON_DISCARD)>0 then
   Duel.SetLP(1-tp,math.ceil(Duel.GetLP(1-tp)/2))
  end
 end
end
function s.aclimit(e,re,tp)
 local loc=re:GetActivateLocation()
 return (loc==LOCATION_GRAVE or loc==LOCATION_REMOVED) and re:IsMonsterEffect()
end
function s.con(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 return re and re:IsSpellTrapEffect() and (c:IsReason(REASON_EFFECT) or (c:IsReason(REASON_COST) and re:IsActivated()))
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() end
 if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) then Duel.Destroy(tc,REASON_EFFECT) end
end
