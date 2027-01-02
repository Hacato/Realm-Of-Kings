--Metallic Hydrogeddon
--Original MasterQuestMaster
local s,id=GetID()
Duel.LoadScript("chemical-utility.lua")
local HYDRO=22587018
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetCode(EFFECT_CHANGE_CODE)
 e1:SetRange(LOCATION_HAND|LOCATION_GRAVE)
 e1:SetValue(HYDRO)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD)
 e2:SetCode(EFFECT_IMMUNE_EFFECT)
 e2:SetRange(LOCATION_MZONE)
 e2:SetTargetRange(LOCATION_MZONE,0)
 e2:SetValue(s.efilter)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
 e3:SetCode(EVENT_SUMMON_SUCCESS)
 e3:SetCountLimit(1,id)
 e3:SetTarget(s.thtg)
 e3:SetOperation(s.thop)
 c:RegisterEffect(e3)
 local e4=e3:Clone()
 e4:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e4)
end
s.listed_names={HYDRO}
s.listed_series={SET_BONDING}
function s.efilter(e,re)
 local c=re:GetHandler()
 return re:IsActivated() and re:IsMonsterEffect() and (c:IsRace(RACE_PYRO) or c:IsAttribute(ATTRIBUTE_FIRE))
end
function s.thfilter(c) return c:IsSetCard(SET_BONDING) and c:IsType(TYPE_SPELL|TYPE_TRAP) and c:IsAbleToHand() end
function s.spfilter(c,e,tp,sc) return c:IsMonster() and ChemicalCost.ListsMonster(sc,c:GetCode()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 or not g:GetFirst():IsLocation(LOCATION_HAND) then return end
 local sc=g:GetFirst()
 Duel.ConfirmCards(1-tp,g)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp,sc) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local sg=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,sc)
  if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
 end
end
