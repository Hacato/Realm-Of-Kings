--Astral Accord — Astra, Supervising Intelligence
-- Original design: Astra Hacato; implementation: Maren Vale
local s,id=GetID()
local SET=0x1a04
local OBS=800000480
local FORECAST=0x1a4
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetCode(0)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetRange(LOCATION_HAND)
 e1:SetCondition(s.spcon)
 e1:SetCost(s.spcost)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 e1:SetCountLimit(1,id)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetCode(0)
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetRange(LOCATION_MZONE)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCost(s.oath)
 e2:SetTarget(s.btg)
 e2:SetOperation(s.bop)
 e2:SetCountLimit(1,{id,1})
 c:RegisterEffect(e2)
 s.initlock()
end
s.listed_series={SET}
s.listed_names={OBS}
function s.spcon(e,tp) return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,OBS),tp,LOCATION_SZONE,0,1,nil) end
function s.rmfilter(c) return c:IsSetCard(SET) and c:IsMonster() and c:IsAbleToRemoveAsCost() end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.oath(e,tp,eg,ep,ev,re,r,rp,0) and Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_GRAVE,0,1,nil) end
 s.oath(e,tp,eg,ep,ev,re,r,rp,1)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 Duel.Remove(Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_GRAVE,0,1,1,nil),POS_FACEUP,REASON_COST)
end
function s.bfilter(c,e,tp) return c:IsFaceup() and c:IsSetCard(SET) and c:HasLevel() and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) end
function s.btg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_REMOVED) and s.bfilter(chkc,e,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.bfilter,tp,LOCATION_REMOVED,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectTarget(tp,s.bfilter,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,LOCATION_REMOVED)
end
function s.bop(e,tp)
 local c=Duel.GetFirstTarget()
 if c and c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP_DEFENSE)>0 then
  local e2=Effect.CreateEffect(e:GetHandler())
  e2:SetType(EFFECT_TYPE_SINGLE)
  e2:SetCode(EFFECT_DISABLE)
  e2:SetReset(RESET_EVENT|RESETS_STANDARD)
  c:RegisterEffect(e2)
  local e3=e2:Clone()
  e3:SetCode(EFFECT_DISABLE_EFFECT)
  c:RegisterEffect(e3)
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
  e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
  e1:SetReset(RESET_EVENT|RESETS_REDIRECT)
  e1:SetValue(LOCATION_REMOVED)
  c:RegisterEffect(e1,true)
 end
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,0)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function s.allowed(c)
 return c:IsRace(RACE_CYBERSE) and c:IsType(TYPE_LINK|TYPE_SYNCHRO)
end
function s.oath(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_OATH)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,c) return c:IsLocation(LOCATION_EXTRA) and not s.allowed(c) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
 aux.addTempLizardCheck(e:GetHandler(),tp,function(e,c) return not (c:IsOriginalRace(RACE_CYBERSE) and c:IsOriginalType(TYPE_LINK|TYPE_SYNCHRO)) end)
end
function s.initlock()
 Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,function(c) return not c:IsSummonLocation(LOCATION_EXTRA) or s.allowed(c) end)
end
