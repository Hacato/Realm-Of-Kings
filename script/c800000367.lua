--Nemleria Dream Defender - Couverture
local s,id=GetID()
local dream=70155677
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_NEGATE|CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_QUICK_O)
 e1:SetCode(EVENT_CHAINING)
 e1:SetRange(LOCATION_HAND)
 e1:SetCountLimit(1,id)
 e1:SetCondition(s.negcon)
 e1:SetCost(s.negcost)
 e1:SetTarget(s.negtg)
 e1:SetOperation(s.negop)
 c:RegisterEffect(e1)
 Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_DRAW)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_REMOVE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(s.drcon)
 e2:SetTarget(s.drtg)
 e2:SetOperation(s.drop)
 c:RegisterEffect(e2)
end
s.listed_names={dream}
s.listed_series={SET_NEMLERIA}
function s.counterfilter(c) return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsType(TYPE_PENDULUM) end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 return rp==1-tp and (re:IsSpellEffect() or re:IsTrapEffect()) and Duel.IsChainNegatable(ev)
 and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,dream),tp,LOCATION_EXTRA,0,1,nil)
end
function s.banfilter(c)
 return not c:IsCode(dream) and c:IsAbleToRemoveAsCost(POS_FACEDOWN)
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 and Duel.IsExistingMatchingCard(s.banfilter,tp,LOCATION_EXTRA,0,2,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,s.banfilter,tp,LOCATION_EXTRA,0,2,2,nil)
 Duel.Remove(g,POS_FACEDOWN,REASON_COST)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_OATH)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,c) return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_PENDULUM) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_HAND)
end
function s.negop(e,tp,eg,ep,ev)
 local c=e:GetHandler()
 if Duel.NegateActivation(ev) and c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function s.drcon(e,tp,eg)
 return eg:IsExists(function(c) return c:IsFacedown() and c:IsPreviousLocation(LOCATION_EXTRA) and c:IsPreviousControler(tp) end,1,nil)
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp)
 Duel.Draw(tp,1,REASON_EFFECT)
end
