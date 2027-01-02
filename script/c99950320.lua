Duel.LoadScript("msmm-later.lua")
local s,id=GetID()
local M=MSMM_LATER
s.listed_series={0x995}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_TO_HAND)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetCondition(function(e) return e:GetHandler():IsPreviousLocation(LOCATION_DECK) end)
 e:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end Duel.ConfirmCards(1-tp,e:GetHandler()) end)
 e:SetTarget(s.revealtg)
 e:SetOperation(s.revealop)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e1:SetTarget(s.target)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
end
function s.shuffle(c) return M.sgirl(c) and c:IsAbleToDeck() end
function s.revealtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.shuffle,tp,LOCATION_SZONE,0,1,nil) end
end
function s.revive(c,e,tp) return M.girl(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) end
function s.revealop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.shuffle,tp,LOCATION_SZONE,0,1,1,nil)
 if #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.revive,tp,LOCATION_GRAVE,0,1,nil,e,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  Duel.SpecialSummon(Duel.SelectMatchingCard(tp,s.revive,tp,LOCATION_GRAVE,0,1,1,nil,e,tp),0,tp,tp,false,false,POS_FACEUP_DEFENSE)
 end
end
function s.back(c) return M.sgirl(c) and c:IsAbleToHand() end
function s.recover(c) return c:IsSetCard(0x995) and not c:IsCode(id) and c:IsAbleToHand() end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 local b1=Duel.IsExistingMatchingCard(s.back,tp,LOCATION_SZONE,0,1,nil) and Duel.IsPlayerCanDraw(tp,1)
 local b2=Duel.IsExistingMatchingCard(s.recover,tp,LOCATION_GRAVE,0,1,nil)
 if chk==0 then return b1 or b2 end
 local o=b1 and b2 and Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2)) or (b1 and 0 or 1)
 e:SetLabel(o)
end
function s.operation(e,tp)
 if e:GetLabel()==0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
  local g=Duel.SelectMatchingCard(tp,s.back,tp,LOCATION_SZONE,0,1,1,nil)
  if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.Draw(tp,1,REASON_EFFECT) end
 else
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  M.search(tp,Duel.SelectMatchingCard(tp,s.recover,tp,LOCATION_GRAVE,0,1,1,nil))
 end
end
