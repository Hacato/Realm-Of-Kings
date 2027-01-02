--Astral Accord — Orion, Vanguard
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
 e1:SetCost(s.oath)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 e1:SetCountLimit(1,id)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_BE_MATERIAL)
 e2:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e2:SetCondition(s.ctcon)
 e2:SetCost(s.oath)
 e2:SetTarget(s.cttg)
 e2:SetOperation(s.ctop)
 e2:SetCountLimit(1,{id,1})
 c:RegisterEffect(e2)
 s.initlock()
end
s.listed_series={SET}
s.listed_names={OBS}
s.counter_list={FORECAST}
function s.spcon(e,tp)
 return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,SET),tp,LOCATION_MZONE,0,1,nil)
end
function s.ctcon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local rc=c:GetReasonCard()
 return c:IsLocation(LOCATION_GRAVE) and (r&(REASON_LINK|REASON_SYNCHRO))~=0 and rc and rc:IsSetCard(SET)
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
function s.obs(c)
 return c:IsFaceup() and c:IsCode(OBS) and c:GetCounter(FORECAST)<6 and c:IsCanAddCounter(FORECAST,1)
end
function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_SZONE) and s.obs(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.obs,tp,LOCATION_SZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.obs,tp,LOCATION_SZONE,0,1,1,nil)
end
function s.ctop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and s.obs(tc) then tc:AddCounter(FORECAST,1) end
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
