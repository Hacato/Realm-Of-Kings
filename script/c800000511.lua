--Flame Archer the Super Graphagas
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()
local CHEM=0x1a05
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,s.mat1,aux.FilterBoolFunctionEx(Card.IsRace,RACE_PYRO))
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e0:SetCode(EFFECT_SPSUMMON_CONDITION)
 e0:SetValue(aux.fuslimit)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetCondition(s.matcon)
 e1:SetValue(2500)
 c:RegisterEffect(e1)
 local e1b=e1:Clone()
 e1b:SetCode(EFFECT_UPDATE_DEFENSE)
 c:RegisterEffect(e1b)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_DESTROY)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCountLimit(1,id)
 e2:SetCondition(function(e) return not s.quick(e:GetHandler()) end)
 e2:SetCost(s.cost)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetCode(EVENT_FREE_CHAIN)
 e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_MAIN_END)
 e3:SetCondition(function(e) return Duel.IsMainPhase() and s.quick(e:GetHandler()) end)
 c:RegisterEffect(e3)
end
s.listed_names={800000502}
s.listed_series={CHEM}
function s.mat1(c,fc,st,tp) return c:IsLevel(7) and c:IsSetCard(CHEM,fc,st,tp) end
function s.matcon(e)
 local c=e:GetHandler()
 return c:IsSummonType(SUMMON_TYPE_FUSION) and c:GetMaterial():IsExists(Card.IsCode,1,nil,800000502)
end
function s.quick(c)
 return c:GetEquipGroup():IsExists(function(eq)
  return eq:IsFaceup() and not eq:IsDisabled() and eq:GetEquipTarget()==c and (eq:IsCode(800000504) or (eq:IsCode(800000501) and c:IsLevel(10)))
 end,1,nil)
end
function s.rmfilter(c) return c:IsLevelAbove(7) and c:IsSetCard(CHEM) and c:IsAbleToRemoveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 Duel.Remove(Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_GRAVE,0,1,1,nil),POS_FACEUP,REASON_COST)
end
function s.atkfilter(c) return c:IsFaceup() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and s.atkfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.atkfilter,tp,0,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 Duel.SelectTarget(tp,s.atkfilter,tp,0,LOCATION_MZONE,1,1,nil)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or tc:IsImmuneToEffect(e) then return end
 local previous=tc:GetAttack()
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(-2000)
 e1:SetReset(RESETS_STANDARD_PHASE_END)
 tc:RegisterEffect(e1)
 if tc:GetAttack()<previous and Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
  Duel.Destroy(g,REASON_EFFECT)
 end
end
