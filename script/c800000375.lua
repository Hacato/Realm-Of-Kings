--Fancy Tower — staged, creator source SWJT023
local s,id=GetID()
local FANCY=0x1A00
local COUNTER_FANCY=0x5f1
s.listed_series={FANCY}
s.counter_place_list={COUNTER_FANCY}
function s.initial_effect(c)
 c:EnableCounterPermit(COUNTER_FANCY,LOCATION_FZONE)
 c:SetCounterLimit(COUNTER_FANCY,3)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e1:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
 e1:SetRange(LOCATION_FZONE)
 e1:SetCondition(s.atkcon)
 e1:SetOperation(s.atkop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_DESTROYED)
 e2:SetRange(LOCATION_FZONE)
 e2:SetOperation(s.ctop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_FZONE)
 e3:SetCost(s.spcost)
 e3:SetTarget(s.sptg)
 e3:SetOperation(s.spop)
 c:RegisterEffect(e3)
end
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
 local a,d=Duel.GetAttacker(),Duel.GetAttackTarget()
 return a and d and a:IsFaceup() and a:IsSetCard(FANCY) and a:GetAttack()<d:GetAttack()
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
 local a=Duel.GetAttacker()
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(1000)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE_CAL)
 a:RegisterEffect(e1)
end
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local n=eg:FilterCount(function(tc) return tc:IsMonster() and tc:IsSetCard(FANCY) end,nil)
 local room=3-c:GetCounter(COUNTER_FANCY)
 if n>0 and room>0 then c:AddCounter(COUNTER_FANCY,math.min(n,room)) end
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsCanRemoveCounter(tp,COUNTER_FANCY,3,REASON_COST) end
 c:RemoveCounter(tp,COUNTER_FANCY,3,REASON_COST)
end
function s.spfilter(c,e,tp)
 return c:IsMonster() and c:IsSetCard(FANCY) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 if not e:GetHandler():IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP) end
end
