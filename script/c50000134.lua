--Cat Partner - Carla
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Xyz.AddProcedure(c,nil,2,2)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(EFFECT_CANNOT_BE_BATTLE_TARGET)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e:SetRange(LOCATION_MZONE)
 e:SetCondition(function(e) return e:GetHandler():IsLinked() end)
 e:SetValue(1)
 c:RegisterEffect(e)
 local e1=e:Clone()
 e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e1:SetValue(aux.tgoval)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCode(EVENT_CHAINING)
 e2:SetCondition(s.condition)
 e2:SetTarget(s.target)
 e2:SetOperation(s.operation)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCountLimit(1)
 e3:SetCost(Cost.DetachFromSelf(1))
 e3:SetTarget(s.toptg)
 e3:SetOperation(s.topop)
 c:RegisterEffect(e3)
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
 local race,typ=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_RACE,CHAININFO_TRIGGERING_TYPE)
 return re:IsMonsterEffect() and race and typ and race&RACE_DRAGON~=0 and typ&TYPE_LINK~=0
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0 end
end
function s.operation(e,tp)
 local hg=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
 if #hg==0 then return end
 local g=hg:RandomSelect(tp,1)
 local tc=g:GetFirst()
 Duel.ConfirmCards(tp,g)
 if tc:IsAbleToDeck() and Duel.IsPlayerCanDraw(1-tp) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then
  Duel.ShuffleDeck(1-tp)
  Duel.Draw(1-tp,1,REASON_EFFECT)
 else Duel.ShuffleHand(1-tp) end
end
function s.toptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 end
end
function s.topop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
 local tc=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
 if tc then Duel.ShuffleDeck(tp);Duel.MoveSequence(tc,SEQ_DECKTOP);Duel.ConfirmDecktop(tp,1) end
end
