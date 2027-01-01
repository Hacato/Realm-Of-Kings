--Astral Accord — System Reinitialization
-- Original design: Astra Hacato; implementation: Maren Vale
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1,id)
 e:SetCondition(s.con)
 e:SetCost(s.lockcost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCountLimit(1,id)
 e2:SetCondition(s.reccon)
 e2:SetCost(s.reccost)
 e2:SetTarget(s.rectg)
 e2:SetOperation(s.recop)
 c:RegisterEffect(e2)
 Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.allowed)
end
s.listed_names={800000480}
s.listed_series={0x1a04}
function s.allowed(c) return not c:IsSummonLocation(LOCATION_EXTRA) or (c:IsRace(RACE_CYBERSE) and c:IsType(TYPE_LINK|TYPE_SYNCHRO)) end
function s.lockcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,c) return c:IsLocation(LOCATION_EXTRA) and not (c:IsRace(RACE_CYBERSE) and c:IsType(TYPE_SYNCHRO|TYPE_LINK)) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
 aux.addTempLizardCheck(e:GetHandler(),tp,function(e,c) return not (c:IsOriginalRace(RACE_CYBERSE) and c:IsOriginalType(TYPE_LINK|TYPE_SYNCHRO)) end)
end
function s.reccost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsAbleToRemoveAsCost() and s.lockcost(e,tp,eg,ep,ev,re,r,rp,0) end
 Duel.Remove(c,POS_FACEUP,REASON_COST)
 s.lockcost(e,tp,eg,ep,ev,re,r,rp,1)
end
function s.con(e,tp) return not Duel.IsExistingMatchingCard(function(c) return not (c:IsFaceup() and c:IsSetCard(0x1a04)) end,tp,LOCATION_MZONE,0,1,nil) end
function s.filter(c,e,tp) return c:IsSetCard(0x1a04) and c:IsLevelBelow(4) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE|LOCATION_REMOVED) and s.filter(chkc,e,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,0)
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and aux.NecroValleyFilter(aux.TRUE)(tc) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then tc:NegateEffects(e:GetHandler()) end
end
function s.reccon(e,tp) return not Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,800000480),tp,LOCATION_SZONE,0,1,nil) end
function s.th(c) return c:IsCode(800000480) and c:IsAbleToHand() end
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.th,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.recop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.th),tp,LOCATION_GRAVE,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) end
end
