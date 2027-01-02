--Plasma Carboneddon
--Original MasterQuestMaster
local s,id=GetID()
Duel.LoadScript("chemical-utility.lua")
local CARBON=15981690
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetCode(EFFECT_CHANGE_CODE)
 e1:SetRange(LOCATION_HAND|LOCATION_GRAVE)
 e1:SetValue(CARBON)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_REMOVE)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_BATTLE_START)
 e2:SetCountLimit(1)
 e2:SetCondition(s.rmcon)
 e2:SetTarget(s.rmtg)
 e2:SetOperation(s.rmop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_SEARCH|CATEGORY_TOHAND|CATEGORY_DECKDES|CATEGORY_TOGRAVE)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetCode(EVENT_TO_GRAVE)
 e3:SetCountLimit(1,id)
 e3:SetTarget(s.thtg)
 e3:SetOperation(s.thop)
 c:RegisterEffect(e3)
end
s.listed_names={CARBON}
s.listed_series={SET_BONDING}
function s.rmcon(e,tp)
 local bc=e:GetHandler():GetBattleTarget()
 return bc and bc:IsFaceup() and bc:IsControler(1-tp) and not bc:IsAttribute(ATTRIBUTE_LIGHT) and not bc:IsRace(RACE_THUNDER)
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local bc=e:GetHandler():GetBattleTarget()
 if chk==0 then return bc and bc:IsAbleToRemove() end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,bc,1,0,0)
end
function s.rmop(e,tp)
 local bc=e:GetHandler():GetBattleTarget()
 if bc and bc:IsRelateToBattle() then Duel.Remove(bc,POS_FACEUP,REASON_EFFECT) end
end
function s.thfilter(c) return c:IsSetCard(SET_BONDING) and c:IsType(TYPE_SPELL|TYPE_TRAP) and c:IsAbleToHand() end
function s.tgfilter(c,sc) return c:IsMonster() and ChemicalCost.ListsMonster(sc,c:GetCode()) and c:IsAbleToGrave() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 or not g:GetFirst():IsLocation(LOCATION_HAND) then return end
 local sc=g:GetFirst()
 Duel.ConfirmCards(1-tp,g)
 if Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil,sc) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
  local sg=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil,sc)
  if #sg>0 then Duel.SendtoGrave(sg,REASON_EFFECT) end
 end
end
