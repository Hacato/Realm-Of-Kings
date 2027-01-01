--Super Graphagas Vapor Lancer
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()
local CHEM=0x1a05
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,s.mat1,aux.FilterBoolFunctionEx(Card.IsRace,RACE_AQUA))
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e0:SetCode(EFFECT_SPSUMMON_CONDITION)
 e0:SetValue(aux.fuslimit)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_DISABLE)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCondition(s.matcon)
 e1:SetOperation(s.negop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_DECKDES|CATEGORY_TOHAND)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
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
function s.negop(e,tp)
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)
 for tc in g:Iter() do
  tc:NegateEffects(e:GetHandler(),RESET_PHASE|PHASE_END,true)
 end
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
function s.thfilter(c) return c:IsFaceup() and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,3) end
 Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,3)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.op(e,tp)
 if Duel.DiscardDeck(tp,3,REASON_EFFECT)~=3 then return end
 local milled=Duel.GetOperatedGroup()
 local ct=milled:FilterCount(function(c) return c:IsLocation(LOCATION_GRAVE) and c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) end,nil)
 if ct==0 then return end
 local g=Duel.GetMatchingGroup(s.thfilter,tp,0,LOCATION_ONFIELD,nil)
 local n=math.min(ct,#g)
 if n<=0 then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_RTOHAND)
 local sg=g:Select(1-tp,n,n,nil)
 Duel.SendtoHand(sg,nil,REASON_EFFECT)
end
