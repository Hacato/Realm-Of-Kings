--Traptrix Todanuhime
local s,id=GetID()
function s.initial_effect(c)
 --Unaffected by "Hole" and "Trap Hole" Normal Traps
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCode(EFFECT_IMMUNE_EFFECT)
 e1:SetValue(s.immfilter)
 c:RegisterEffect(e1)
 --Send itself from hand/field; Summon a Traptrix from Deck, then optional search
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_SEARCH)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetRange(LOCATION_HAND+LOCATION_MZONE)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetCountLimit(1,id)
 e2:SetCost(s.spcost)
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
 --Revive when a Trap Card is activated
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetRange(LOCATION_GRAVE)
 e3:SetCode(EVENT_CHAINING)
 e3:SetCountLimit(1,{id,1})
 e3:SetCondition(s.trapcon)
 e3:SetTarget(s.revtg)
 e3:SetOperation(s.revop)
 c:RegisterEffect(e3)
 --Same revival effect if you Special Summon a Traptrix from the Extra Deck
 local e4=e3:Clone()
 e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e4:SetProperty(EFFECT_FLAG_DELAY)
 e4:SetCode(EVENT_SPSUMMON_SUCCESS)
 e4:SetCondition(s.extcon)
 c:RegisterEffect(e4)
end
s.listed_series={SET_TRAPTRIX,SET_HOLE,SET_TRAP_HOLE}
function s.holefilter(c)
 return c:IsNormalTrap() and (c:IsSetCard(SET_HOLE) or c:IsSetCard(SET_TRAP_HOLE))
end
function s.immfilter(e,te)
 return s.holefilter(te:GetHandler())
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsAbleToGraveAsCost() end
 Duel.SendtoGrave(c,REASON_COST)
end
function s.spfilter(c,e,tp)
 return c:IsSetCard(SET_TRAPTRIX) and c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.thfilter(c)
 return s.holefilter(c) and c:IsAbleToHand()
end
function s.highest(tp)
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
 if #g==0 then return false end
 local mg=g:GetMaxGroup(Card.GetBaseAttack)
 return #mg>0 and mg:IsExists(Card.IsControler,1,nil,1-tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetMZoneCount(tp,e:GetHandler())>0
  and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
 if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0
  and s.highest(tp) and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
  and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local tg=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
  if #tg>0 then
   Duel.SendtoHand(tg,nil,REASON_EFFECT)
   Duel.ConfirmCards(1-tp,tg)
  end
 end
end
function s.trapcon(e,tp,eg,ep,ev,re,r,rp)
 return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsTrapEffect()
end
function s.extfilter(c,tp)
 return c:IsFaceup() and c:IsSummonPlayer(tp) and c:IsSetCard(SET_TRAPTRIX) and c:IsSummonLocation(LOCATION_EXTRA)
end
function s.extcon(e,tp,eg,ep,ev,re,r,rp)
 return eg:IsExists(s.extfilter,1,nil,tp)
end
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_GRAVE)
end
function s.revop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
  Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
 end
end
