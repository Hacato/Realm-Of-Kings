local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_SPSUMMON_PROC) e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetRange(LOCATION_HAND) e:SetCountLimit(1,{id,0}) e:SetCondition(s.spcon) c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0)) e1:SetCategory(CATEGORY_DECKDES)
 e1:SetType(EFFECT_TYPE_IGNITION) e1:SetRange(LOCATION_MZONE) e1:SetCountLimit(1,{id,1})
 e1:SetTarget(s.tg) e1:SetOperation(s.op) c:RegisterEffect(e1)
end
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
end
function s.count(tp) return Duel.GetMatchingGroupCount(aux.FaceupFilter(Card.IsRace,RACE_WYRM),tp,LOCATION_MZONE,0,nil)*2 end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local n=s.count(tp)
 if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)<=2 and n>0 and Duel.IsPlayerCanDiscardDeck(tp,n) end
 Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,n)
end
function s.op(e,tp)
 local n=s.count(tp) local c=e:GetHandler()
 if n==0 or not Duel.IsPlayerCanDiscardDeck(tp,n) then return end
 if Duel.DiscardDeck(tp,n,REASON_EFFECT)>0 and Duel.GetOperatedGroup():FilterCount(function(tc) return tc:IsLocation(LOCATION_GRAVE) and tc:IsMonster() end,nil)>=2
 and c:IsRelateToEffect(e) and c:IsFaceup() then
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE) e1:SetCode(EFFECT_DOUBLE_TRIBUTE) e1:SetValue(function(e,tc) return tc:IsRace(RACE_WYRM) end)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(e1)
 end
end
