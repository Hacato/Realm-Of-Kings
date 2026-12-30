--Link, Deku Scrub
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,function(c) return c:IsLevelBelow(4) and c:IsRace(RACE_PLANT) end,1,1)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_SPSUMMON_SUCCESS)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetCountLimit(1,id)
 e:SetCondition(function(e) return e:GetHandler():IsLinkSummoned() end)
 e:SetTarget(s.thtg)
 e:SetOperation(s.thop)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_REMOVE)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_MZONE)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e1:SetCountLimit(1,{id,1})
 e1:SetCost(Cost.SelfTribute)
 e1:SetTarget(s.rmtg)
 e1:SetOperation(s.rmop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
 e2:SetCode(EVENT_PHASE|PHASE_STANDBY)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCountLimit(1,{id,2})
 e2:SetCondition(function(e,tp) return Duel.IsTurnPlayer(tp) and e:GetHandler():IsReason(REASON_RELEASE) end)
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
end
s.listed_names={50000397}
function s.thfilter(c) return c:IsCode(50000397) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
end
function s.rmfilter(c) return c:IsFacedown() and c:IsAbleToRemove() end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and s.rmfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.rmfilter,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectTarget(tp,s.rmfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
function s.rmop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc:IsRelateToEffect(e) then Duel.Remove(tc,POS_FACEUP,REASON_EFFECT) end
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_GRAVE)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_REMOVED)
end
function s.bfilter(c,tp) return c:GetOwner()==tp and c:IsAbleToHand() end
function s.spop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.bfilter,tp,LOCATION_REMOVED,LOCATION_REMOVED,1,1,nil,tp)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
end
