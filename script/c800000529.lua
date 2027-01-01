local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_SPSUMMON_PROC) e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetRange(LOCATION_HAND) e:SetCountLimit(1,{id,0}) e:SetCondition(s.spcon) c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c) e1:SetDescription(aux.Stringid(id,0)) e1:SetCategory(CATEGORY_DECKDES|CATEGORY_TOHAND)
 e1:SetType(EFFECT_TYPE_IGNITION) e1:SetRange(LOCATION_MZONE) e1:SetCountLimit(1,{id,1})
 e1:SetCondition(s.con) e1:SetTarget(s.tg) e1:SetOperation(s.op) c:RegisterEffect(e1)
end
s.listed_names={800000528} s.listed_series={0x801}
function s.con(e,tp) return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,800000528),tp,LOCATION_MZONE,0,1,nil) end
function s.spcon(e,c)
 if not c then return true end local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and s.con(e,tp)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,3) end Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,3)
end
function s.hit(c) return c:IsLocation(LOCATION_GRAVE) and c:IsRace(RACE_WYRM) and c:IsAttribute(ATTRIBUTE_FIRE) end
function s.th(c) return c:IsSetCard(0x801) and c:IsSpell() and c:IsType(TYPE_FIELD|TYPE_EQUIP) and c:IsAbleToHand() end
function s.op(e,tp)
 if not Duel.IsPlayerCanDiscardDeck(tp,3) then return end
 if Duel.DiscardDeck(tp,3,REASON_EFFECT)>0 and Duel.GetOperatedGroup():IsExists(s.hit,1,nil) then
 local g=Duel.GetMatchingGroup(s.th,tp,LOCATION_GRAVE,0,nil)
 if #g==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return end
 Duel.BreakEffect() local sg=g:Select(tp,1,1,nil)
 local tc=sg:GetFirst() local typ=tc:IsType(TYPE_FIELD) and TYPE_EQUIP or TYPE_FIELD
 local g2=g:Filter(Card.IsType,tc,typ)
 if #g2>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then sg:Merge(g2:Select(tp,1,1,nil)) end
 Duel.SendtoHand(sg,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,sg)
 end
end
