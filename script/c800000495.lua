--Melt the Aqueous Fairy
local s,id=GetID()
local CHEM=0x1a05
local RACES=RACE_PYRO|RACE_AQUA|RACE_THUNDER
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_HAND|LOCATION_GRAVE)
 e1:SetCountLimit(1,id)
 e1:SetCost(s.spcost)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(s.thcost)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EFFECT_DESTROY_REPLACE)
 e3:SetRange(LOCATION_GRAVE)
 e3:SetCountLimit(1,{id,2})
 e3:SetTarget(s.reptg)
 e3:SetValue(s.repval)
 e3:SetOperation(s.repop)
 c:RegisterEffect(e3)
end
s.listed_series={CHEM}
function s.spcfilter(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsAbleToGraveAsCost() end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.IsExistingMatchingCard(s.spcfilter,tp,LOCATION_HAND,0,1,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.spcfilter,tp,LOCATION_HAND,0,1,1,c),REASON_COST)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,c:GetLocation())
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function s.tdcfilter(c) return c:IsSetCard(CHEM) and c:IsType(TYPE_SPELL) and c:IsType(TYPE_EQUIP) and c:IsAbleToDeckAsCost() end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.tdcfilter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.tdcfilter,tp,LOCATION_GRAVE,0,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.thfilter(c) return c:IsSetCard(CHEM) and c:IsMonster() and c:HasLevel() and c:IsLevelAbove(7) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.repfilter(c,tp)
 return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp) and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(RACES) and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsAbleToRemove() and eg:IsExists(s.repfilter,1,nil,tp) end
 if not Duel.SelectEffectYesNo(tp,c,96) then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE)
 local g=eg:FilterSelect(tp,s.repfilter,1,1,nil,tp)
 e:SetLabelObject(g:GetFirst())
 return true
end
function s.repval(e,c) return c==e:GetLabelObject() end
function s.repop(e,tp) Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT|REASON_REPLACE) end
