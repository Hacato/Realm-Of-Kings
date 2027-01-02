--Jogen, the Insect Mayakashi
local s,id=GetID()
function s.initial_effect(c)
 c:SetUniqueOnField(1,0,id)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_QUICK_O)
 e1:SetCode(EVENT_BECOME_TARGET)
 e1:SetRange(LOCATION_GRAVE)
 e1:SetCountLimit(1,0,EFFECT_COUNT_CODE_CHAIN)
 e1:SetCondition(s.spcon)
 e1:SetCost(s.spcost)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EVENT_BE_BATTLE_TARGET)
 e2:SetCondition(s.btcon)
 c:RegisterEffect(e2)
 Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
s.listed_series={SET_MAYAKASHI}
function s.counterfilter(c)
 return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsSetCard(SET_MAYAKASHI)
end
function s.mfilter(c,tp)
 return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp) and c:IsSetCard(SET_MAYAKASHI)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
 return rp==1-tp and eg:IsExists(s.mfilter,1,nil,tp)
end
function s.btcon(e,tp,eg)
 return Duel.GetAttacker():IsControler(1-tp) and eg:IsExists(s.mfilter,1,nil,tp)
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_OATH)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,c) return c:IsLocation(LOCATION_EXTRA) and not c:IsSetCard(SET_MAYAKASHI) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
