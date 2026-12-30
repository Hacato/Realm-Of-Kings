--The Great Deku Tree
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,function(c) return c:IsLevelBelow(4) and c:IsRace(RACE_PLANT) end,1,1)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_SPSUMMON_SUCCESS)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetCondition(function(e) return e:GetHandler():IsLinkSummoned() end)
 e:SetTarget(s.thtg)
 e:SetOperation(s.thop)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CANNOT_BE_BATTLE_TARGET)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCondition(function(e) local c=e:GetHandler();return Duel.IsExistingMatchingCard(Card.IsMonster,c:GetControler(),LOCATION_MZONE,0,1,c) end)
 e1:SetValue(1)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e2:SetValue(aux.tgoval)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCountLimit(1)
 e3:SetCost(Cost.Discard())
 e3:SetTarget(s.sptg)
 e3:SetOperation(s.spop)
 c:RegisterEffect(e3)
end
s.listed_names={50000393}
function s.thfilter(c) return c:IsCode(50000393) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
end
function s.spfilter(c,e,tp,zone)
 return c:IsRace(RACE_PLANT) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE,tp,zone)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local zone=e:GetHandler():GetLinkedZone(tp)
 if chk==0 then return zone~=0 and Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp,zone) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 local zone=c:GetLinkedZone(tp)
 if zone==0 or Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,zone)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE,zone) end
end
