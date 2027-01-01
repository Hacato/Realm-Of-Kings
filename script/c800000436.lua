--Aqua Stingray
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCode(EFFECT_DIRECT_ATTACK)
 e2:SetCondition(function(e) local c=e:GetHandler() return not c:GetColumnGroup():IsExists(Card.IsControler,1,nil,1-c:GetControler()) end)
 c:RegisterEffect(e2)
end
function s.zones(c,tp)
 local seq=c:GetSequence()
 if seq>4 then return 0 end
 local mask=0
 if seq>0 and Duel.CheckLocation(tp,LOCATION_MZONE,seq-1) then mask=mask|1<<(seq-1) end
 if seq<4 and Duel.CheckLocation(tp,LOCATION_MZONE,seq+1) then mask=mask|1<<(seq+1) end
 return mask
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.zones(e:GetHandler(),tp)~=0 end
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or c:IsControler(1-tp) then return end
 local mask=s.zones(c,tp)
 if mask==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)
 local z=Duel.SelectDisableField(tp,1,LOCATION_MZONE,0,0xffffff&(~mask))
 Duel.MoveSequence(c,math.floor(math.log(z,2)))
end
