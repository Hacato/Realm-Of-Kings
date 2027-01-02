--Performapal Odd-Eyes Mer-Maid
local s,id=GetID()
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_PZONE)
 e1:SetCountLimit(1,id)
 e1:SetTarget(s.pstg)
 e1:SetOperation(s.psop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(s.thcon)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCountLimit(1,{id,2})
 e3:SetCondition(s.lvcon)
 e3:SetOperation(s.lvop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 e4:SetCode(EVENT_BE_MATERIAL)
 e4:SetCondition(s.efcon)
 e4:SetOperation(s.efop)
 c:RegisterEffect(e4)
end
s.listed_series={SET_PERFORMAPAL,SET_ODD_EYES}
function s.psfilter(c) return c:IsMonster() and c:IsSetCard(SET_PERFORMAPAL) and c:IsAbleToExtra() end
function s.pstg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,SUMMON_TYPE_SPECIAL+1,tp,false,false)
  and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.psfilter),tp,LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_PZONE)
end
function s.psop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.psfilter),tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 local c=e:GetHandler()
 if tc and Duel.SendtoExtraP(tc,tp,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_EXTRA) and c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
  Duel.SpecialSummon(c,SUMMON_TYPE_SPECIAL+1,tp,tp,false,false,POS_FACEUP)
 end
end
function s.thcon(e)
 local c=e:GetHandler()
 return c:IsSummonType(SUMMON_TYPE_PENDULUM) or (c:GetSummonType()==SUMMON_TYPE_SPECIAL+1 and c:GetReasonEffect() and c:GetReasonEffect():GetHandler()==c)
end
-- Exact currently available printed Spell/Trap text containing Performapal.
local spellrefs={5672432,11050415,11481610,22765132,27813661,36415522,46066477,55553602,62161698,71705144,78184733,79777187,95254840}
function s.thfilter(c) return c:IsSpellTrap() and c:IsOriginalCode(table.unpack(spellrefs)) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.lvcon(e,tp) return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,SET_ODD_EYES),tp,LOCATION_MZONE,0,1,nil) end
function s.lvop(e,tp)
 local c=e:GetHandler()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_LEVEL)
 e1:SetValue(3)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e1)
end
function s.efcon(e,tp,eg,ep,ev,re,r,rp)
 local rc=e:GetHandler():GetReasonCard()
 return (r&REASON_XYZ)~=0 and rc and rc:IsSetCard(SET_ODD_EYES)
end
function s.efop(e,tp)
 local rc=e:GetHandler():GetReasonCard()
 local e1=Effect.CreateEffect(rc)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetCondition(function(e) return e:GetHandler():IsXyzSummoned() end)
 e1:SetTarget(s.thtg2)
 e1:SetOperation(s.thop2)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 rc:RegisterEffect(e1,true)
end
function s.thfilter2(c) return c:IsMonster() and c:IsSetCard(SET_PERFORMAPAL) and not c:IsCode(id) and c:IsAbleToHand() end
function s.thtg2(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter2,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop2(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter2,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
