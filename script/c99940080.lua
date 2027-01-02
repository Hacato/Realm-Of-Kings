--NGNL Checkmate Declaration
local s,id=GetID()
s.listed_series={0x994}
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCountLimit(1,id)
 e1:SetTarget(s.target)
 e1:SetOperation(s.activate)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND|CATEGORY_HANDES)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCondition(function(e) return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and not e:GetHandler():HasFlagEffect(id) end)
 e2:SetCost(s.gycost)
 e2:SetTarget(s.gytg)
 e2:SetOperation(s.gyop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EVENT_TO_GRAVE)
 e3:SetOperation(function(e) e:GetHandler():RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1) end)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,2))
 e4:SetCategory(CATEGORY_TOHAND)
 e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e4:SetCode(EVENT_TO_GRAVE)
 e4:SetProperty(EFFECT_FLAG_DELAY)
 e4:SetCondition(function(e) local c=e:GetHandler() return c:IsReason(REASON_EFFECT) and c:IsPreviousLocation(LOCATION_HAND|LOCATION_DECK) end)
 e4:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return e:GetHandler():IsAbleToHand() end Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,tp,LOCATION_GRAVE) end)
 e4:SetOperation(function(e,tp) local c=e:GetHandler() if c:IsRelateToEffect(e) and Duel.SendtoHand(c,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,c) end end)
 c:RegisterEffect(e4)
end
function s.pzfilter(c,e,tp)
 return c:IsSetCard(0x994) and c:IsFaceup() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.pzfilter,tp,LOCATION_PZONE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_PZONE)
end
function s.placefilter(c)
 return c:IsSetCard(0x994) and c:IsType(TYPE_PENDULUM) and not c:IsForbidden()
end
function s.activate(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.pzfilter,tp,LOCATION_PZONE,0,1,1,nil,e,tp):GetFirst()
 if not tc or Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 or not Duel.CheckPendulumZones(tp) then return end
 local g=Duel.GetMatchingGroup(s.placefilter,tp,LOCATION_DECK,0,nil)
 local ct=(Duel.CheckLocation(tp,LOCATION_PZONE,0) and 1 or 0)+(Duel.CheckLocation(tp,LOCATION_PZONE,1) and 1 or 0)
 if #g>0 and ct>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
  local sg=g:Select(tp,1,math.min(ct,#g),nil)
  for sc in sg:Iter() do Duel.MoveToField(sc,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end
 end
end
function s.gycost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsAbleToDeckAsCost() end
 Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.ownfilter(c) return c:IsSetCard(0x994) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand() end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return false end
 if chk==0 then return Duel.IsExistingTarget(s.ownfilter,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingTarget(Card.IsAbleToHand,tp,0,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local g1=Duel.SelectTarget(tp,s.ownfilter,tp,LOCATION_MZONE,0,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local g2=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,0,LOCATION_MZONE,1,1,nil)
 g1:Merge(g2)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g1,2,0,0)
end
function s.gyop(e,tp)
 local g=Duel.GetTargetCards(e)
 if #g~=2 or Duel.SendtoHand(g,nil,REASON_EFFECT)~=2 then return end
 Duel.BreakEffect()
 local g1=Duel.GetFieldGroup(tp,LOCATION_HAND,0):Filter(Card.IsDiscardable,nil)
 local g2=Duel.GetFieldGroup(1-tp,LOCATION_HAND,0):Filter(Card.IsDiscardable,nil)
 if #g1==0 or #g2==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
 local sg=g1:Select(tp,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_DISCARD)
 sg:Merge(g2:Select(1-tp,1,1,nil))
 Duel.SendtoGrave(sg,REASON_EFFECT|REASON_DISCARD)
end
