--Rise of the Princesses
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_DISABLE)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1,id)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_TRAP_ACT_IN_HAND)
 e2:SetCondition(s.hcon)
 c:RegisterEffect(e2)
end
s.listed_names={50000607,50000612}
function s.hcon(e)
 return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,50000607,50000612),e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
function s.filter(c)
 return c:IsMonster() and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup())
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE|LOCATION_GRAVE) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,1,1,nil)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or (tc:IsLocation(LOCATION_MZONE) and not tc:IsFaceup()) then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e1:SetCode(EVENT_CHAIN_SOLVING)
 e1:SetLabel(tc:GetRace())
 e1:SetReset(RESET_PHASE|PHASE_END)
 e1:SetOperation(s.negop)
 Duel.RegisterEffect(e1,tp)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
 local race=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_RACE)
 if re:IsMonsterEffect() and race&e:GetLabel()~=0 and Duel.IsChainDisablable(ev) then
  Duel.NegateEffect(ev)
 end
end
