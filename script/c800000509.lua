--Super Graphagas Plasma Saber
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()
local CHEM=0x1a05
local R=RACE_PYRO|RACE_AQUA|RACE_THUNDER
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,s.mat1,aux.FilterBoolFunctionEx(Card.IsRace,RACE_THUNDER))
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e0:SetCode(EFFECT_SPSUMMON_CONDITION)
 e0:SetValue(aux.fuslimit)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCountLimit(1,id)
 e1:SetCondition(s.lockcon)
 e1:SetOperation(s.lockop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_ATKCHANGE)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(function(e) return not s.quick(e:GetHandler()) end)
 e2:SetCost(s.atkcost)
 e2:SetTarget(s.atktg)
 e2:SetOperation(s.atkop)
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
function s.quick(c)
 return c:GetEquipGroup():IsExists(function(eq)
  return eq:IsFaceup() and not eq:IsDisabled() and eq:GetEquipTarget()==c and (eq:IsCode(800000504) or (eq:IsCode(800000501) and c:IsLevel(10)))
 end,1,nil)
end
function s.lockcon(e)
 local c=e:GetHandler()
 return c:IsSummonType(SUMMON_TYPE_FUSION) and c:GetMaterial():IsExists(Card.IsCode,1,nil,800000502)
end
function s.lockop(e,tp)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
 e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
 e1:SetTarget(function(e,c) return not c:IsAttribute(ATTRIBUTE_FIRE) end)
 e1:SetReset(RESET_PHASE|PHASE_END|RESET_SELF_TURN|RESET_OPPO_TURN,Duel.IsTurnPlayer(1-tp) and 3 or 2)
 Duel.RegisterEffect(e1,tp)
end
function s.rmfilter(c) return c:IsLevelAbove(7) and c:IsSetCard(CHEM) and c:IsAbleToRemoveAsCost() end
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 Duel.Remove(Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_GRAVE,0,1,1,nil),POS_FACEUP,REASON_COST)
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,CHEM),tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsRace,R),tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
end
function s.atkop(e,tp)
 local g=Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsRace,R),tp,LOCATION_MZONE,LOCATION_MZONE,nil)
 local mask=0
 for tc in g:Iter() do mask=mask|(tc:GetRace()&R) end
 local ct=aux.popcount(mask)*500
 if ct==0 then return end
 local mg=Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsSetCard,CHEM),tp,LOCATION_MZONE,0,nil)
 for tc in mg:Iter() do
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_UPDATE_ATTACK)
  e1:SetValue(ct)
  e1:SetReset(RESETS_STANDARD_PHASE_END)
  tc:RegisterEffect(e1)
 end
end
