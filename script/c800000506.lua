--Alchemicalize Salamandra
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()
local SAL=800000520
local R=RACE_PYRO|RACE_AQUA|RACE_THUNDER
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,SAL,s.matfilter)
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e0:SetCode(EFFECT_SPSUMMON_CONDITION)
 e0:SetValue(aux.fuslimit)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_DESTROY|CATEGORY_ATKCHANGE)
 e1:SetType(EFFECT_TYPE_QUICK_O)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1,id)
 e1:SetTarget(s.destg)
 e1:SetOperation(s.desop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_DISABLE)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_CHAINING)
 e2:SetRange(LOCATION_MZONE)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(s.negcon)
 e2:SetCost(s.negcost)
 e2:SetTarget(s.negtg)
 e2:SetOperation(s.negop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetCategory(CATEGORY_DECKDES|CATEGORY_DAMAGE)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_GRAVE)
 e3:SetCountLimit(1,{id,2})
 e3:SetCondition(s.gycon)
 e3:SetCost(s.gycost)
 e3:SetTarget(s.gytg)
 e3:SetOperation(s.gyop)
 c:RegisterEffect(e3)
end
s.listed_names={SAL}
s.listed_series={0x1a05}
function s.matfilter(c,fc,sumtype,tp) return c:IsAttribute(ATTRIBUTE_FIRE,fc,sumtype,tp) and c:IsRace(R,fc,sumtype,tp) end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetFieldGroup(tp,LOCATION_SZONE|LOCATION_FZONE,LOCATION_SZONE|LOCATION_FZONE)
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
function s.desop(e,tp)
 local g=Duel.GetFieldGroup(tp,LOCATION_SZONE|LOCATION_FZONE,LOCATION_SZONE|LOCATION_FZONE)
 local ct=Duel.Destroy(g,REASON_EFFECT)
 if ct==0 then return end
 local og=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
 for tc in og:Iter() do
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_UPDATE_ATTACK)
  e1:SetValue(-ct*1000)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(e1)
 end
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 -- Spell/Trap Card activations are on-field even when activated from hand.
 return ep==1-tp and ((re:GetActivateLocation()&LOCATION_ONFIELD)~=0 or (re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsSpellTrapEffect() and re:GetHandler():IsOnField()))
end
function s.sendfilter(c) return c:IsAbleToGraveAsCost() end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.sendfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.sendfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,1,nil)
 Duel.SendtoGrave(g,REASON_COST)
end
function s.negfilter(c) return c:IsFaceup() and c:IsNegatable() end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() and s.negfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.negfilter,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_NEGATE)
 local g=Duel.SelectTarget(tp,s.negfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
function s.negop(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 Duel.NegateRelatedChain(tc,RESET_TURN_SET)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_DISABLE)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_SELF_TURN|RESET_OPPO_TURN,Duel.IsTurnPlayer(tp) and 3 or 2)
 tc:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_DISABLE_EFFECT)
 e2:SetValue(RESET_TURN_SET)
 tc:RegisterEffect(e2)
 -- A continuous/equip/field Spell/Trap's card effect is also suppressed.
 if tc:IsType(TYPE_TRAPMONSTER) then
  local e3=e1:Clone()
  e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
  tc:RegisterEffect(e3)
 end
end
function s.gycon(e,tp) return Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0 end
function s.gycost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsAbleToExtraAsCost() end
 Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,3) end
 Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,3)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,900)
end
function s.gyop(e,tp)
 if Duel.DiscardDeck(tp,3,REASON_EFFECT)~=3 then return end
 local g=Duel.GetOperatedGroup():Filter(function(c) return c:IsLocation(LOCATION_GRAVE) and c:IsMonster() and c:IsRace(R) end,nil)
 if #g==3 and g:CheckDifferentPropertyBinary(function(c) return c:GetRace()&R end) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
  Duel.Damage(1-tp,900,REASON_EFFECT)
 end
end
