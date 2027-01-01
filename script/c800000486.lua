-- Astral Accord — Celestial Relay
-- Original design: Astra Hacato; implementation: Maren Vale
local s,id=GetID()
local SET=0x1a04
local FC=0x1a4
local OBS=800000480
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsSetCard,SET),2,2)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
 e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCountLimit(1,{id,0})
 e1:SetCondition(function(e) return e:GetHandler():IsLinkSummoned() end)
 e1:SetTarget(s.thtg)
 e1:SetOperation(s.thop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(s.cost)
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
end
s.listed_series={SET}
s.listed_names={OBS}
s.counter_list={FC}
function s.thfilter(c)
 return c:IsCode(OBS) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,FC,2,REASON_COST) end
 Duel.RemoveCounter(tp,1,0,FC,2,REASON_COST)
end
function s.spfilter(c,e,tp,zone)
 return c:IsSetCard(SET) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local zone=e:GetHandler():GetLinkedZone(tp)&ZONES_MMZ
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp,zone) end
 if chk==0 then return zone~=0 and Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)>0 and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp,zone) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,zone)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or not tc or not tc:IsRelateToEffect(e) or not aux.NecroValleyFilter(aux.TRUE)(tc) then return end
 local zone=c:GetLinkedZone(tp)&ZONES_MMZ
 if zone==0 then return end
 if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP,zone) then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_DISABLE)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(e1,true)
  local e2=e1:Clone()
  e2:SetCode(EFFECT_DISABLE_EFFECT)
  e2:SetValue(RESET_TURN_SET)
  tc:RegisterEffect(e2,true)
  local e3=Effect.CreateEffect(c)
  e3:SetType(EFFECT_TYPE_SINGLE)
  e3:SetDescription(3300)
  e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT)
  e3:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
  e3:SetValue(LOCATION_REMOVED)
  e3:SetReset(RESET_EVENT|RESETS_REDIRECT)
  tc:RegisterEffect(e3,true)
 end
 Duel.SpecialSummonComplete()
end
