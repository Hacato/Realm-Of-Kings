--Demolition Sacred Land Dragon Roller Road
--Rush-to-TCG implementation: Maren Vale
local s,id=GetID()
local SET=0x801
local GATE=800000527
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_SUMMON_PROC)
 e1:SetCondition(s.ntcon)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetRange(LOCATION_HAND)
 e2:SetCountLimit(1,{id,0})
 e2:SetCondition(s.spcon)
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e3:SetCode(EVENT_SUMMON_SUCCESS)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetCategory(CATEGORY_DECKDES+CATEGORY_TOHAND)
 e3:SetCountLimit(1,{id,1})
 e3:SetTarget(s.tg)
 e3:SetOperation(s.op)
 c:RegisterEffect(e3)
end
s.listed_names={GATE}
s.listed_series={SET}
function s.ntcon(e,c,minc)
 if c==nil then return true end
 local tp=c:GetControler()
 return minc==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsType,TYPE_FUSION),tp,0,LOCATION_MZONE,1,nil)
end
function s.spcon(e,tp)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,SET),tp,LOCATION_MZONE,0,1,nil)
  and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_FZONE,0,1,nil)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,0)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function s.isgate(c) return c:IsCode(GATE) and c:IsAbleToHand() end
function s.isequip(c) return c:IsSetCard(SET) and c:IsType(TYPE_EQUIP) and c:IsAbleToHand() end
function s.thfilter(c) return s.isgate(c) or s.isequip(c) end
function s.thcheck(g,e,tp,mg)
 return g:FilterCount(s.isgate,nil)<=1 and g:FilterCount(s.isequip,nil)<=1
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,2) end
 Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,2)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.op(e,tp)
 if not Duel.IsPlayerCanDiscardDeck(tp,2) then return end
 if Duel.DiscardDeck(tp,2,REASON_EFFECT)<=0 then return end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,nil)
 if #g==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,3)) then return end
 Duel.BreakEffect()
 local sg=aux.SelectUnselectGroup(g,e,tp,1,2,s.thcheck,1,tp,HINTMSG_ATOHAND)
 if #sg>0 and Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,sg) end
end
