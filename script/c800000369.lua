--Hungry Fast Food
local s,id=GetID()
local SET_HUNGRY=0x2816
local BURGER=30243636
local FAST_RECIPE=800000236
local VENDING=800000247
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e1:SetTarget(s.thtg)
 e1:SetOperation(s.thop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOGRAVE)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_FZONE)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.gytg)
 e2:SetOperation(s.gyop)
 c:RegisterEffect(e2)
end
s.listed_names={BURGER,FAST_RECIPE,VENDING}
s.listed_series={SET_HUNGRY}
function s.thfilter(c)
 return ((c:IsMonster() and c:IsSetCard(SET_HUNGRY)) or c:IsCode(BURGER,FAST_RECIPE,VENDING))
 and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  e:SetLabel(1)
  e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 else
  e:SetLabel(0)
  e:SetCategory(0)
 end
end
function s.thop(e,tp)
 if not e:GetHandler():IsRelateToEffect(e) or e:GetLabel()==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then
  Duel.SendtoHand(g,nil,REASON_EFFECT)
  Duel.ConfirmCards(1-tp,g)
 end
end
function s.gyfilter(c)
 return c:IsMonster() and c:IsSetCard(SET_HUNGRY) and c:IsLevel(3) and c:IsAbleToGrave()
end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.gyop(e,tp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.gyfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end
end
