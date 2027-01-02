--Veda the Cubic Vessel
--Original Japanese source; fan card implementation by Maren Vale
local s,id=GetID()
local CUBIC=0xe3
local VIJAM=15610297
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_HAND)
 e1:SetCountLimit(1,{id,0})
 e1:SetCondition(s.handcon)
 e1:SetTarget(s.handtg)
 e1:SetOperation(s.handop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SUMMON_SUCCESS)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
 local e2b=e2:Clone()
 e2b:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e2b)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetCategory(CATEGORY_TOHAND)
 e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e3:SetCode(EVENT_REMOVE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetCountLimit(1,{id,2})
 e3:SetCondition(s.thcon)
 e3:SetTarget(s.thtg)
 e3:SetOperation(s.thop)
 c:RegisterEffect(e3)
end
s.listed_names={VIJAM}
s.listed_series={CUBIC,0x202}
function s.vijam(c)
 return c:IsCode(VIJAM) and (not c:IsLocation(LOCATION_ONFIELD) or c:IsFaceup())
end
function s.handcon(e,tp)
 return Duel.IsExistingMatchingCard(s.vijam,tp,LOCATION_ONFIELD|LOCATION_GRAVE,0,1,nil)
end
function s.handtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,0)
end
function s.handop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function s.spfilter(c,e,tp)
 return c:IsSetCard(CUBIC) and not c:IsCode(id) and c:IsSummonableCard() and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.spop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE) end
end
function s.thfilter(c,tp)
 return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD|LOCATION_GRAVE) and c:IsOwner(tp)
  and c:IsLocation(LOCATION_REMOVED) and c:IsAbleToHand()
end
function s.thcon(e,tp,eg)
 return eg:IsExists(s.thfilter,1,nil,tp)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return eg:IsExists(s.thfilter,1,nil,tp) end
 local g=eg:Filter(s.thfilter,nil,tp)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,tp,LOCATION_REMOVED)
end
function s.thop(e,tp,eg)
 local g=eg:Filter(s.thfilter,nil,tp)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local sg=g:Select(tp,1,1,nil)
 if #sg>0 and Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,sg) end
end
