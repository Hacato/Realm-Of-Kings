--Fancy HERO Aqua Kosmos
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,aux.FilterBoolFunction(Card.IsCode,800000436),1,1,Synchro.NonTuner(function(c) return c:IsCode(800000392) end),1,1)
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
 e2:SetCondition(function(e) local c=e:GetHandler() return c:GetColumnGroup():IsExists(Card.IsControler,1,nil,1-c:GetControler()) end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCode(EFFECT_IMMUNE_EFFECT)
 e3:SetValue(function(e,re) return e:GetHandler():GetColumnGroup():IsContains(re:GetHandler()) end)
 c:RegisterEffect(e3)
 local e4=e3:Clone()
 e4:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 c:RegisterEffect(e4)

 local ep=Effect.CreateEffect(c)
 ep:SetDescription(aux.Stringid(id,1))
 ep:SetCategory(CATEGORY_TODECK+CATEGORY_TOHAND)
 ep:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
 ep:SetCode(EVENT_PHASE|PHASE_END)
 ep:SetRange(LOCATION_MZONE)
 ep:SetCountLimit(1)
 ep:SetOperation(s.endop)
 c:RegisterEffect(ep)
end
s.listed_names={800000436,800000392,800000391}
s.listed_series={0x9008,0x1a01}
function s.endop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 or not c:IsLocation(LOCATION_EXTRA) then return end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(function(tc) return tc:IsCode(800000391) and tc:IsAbleToHand() end),tp,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local sg=g:Select(tp,1,1,nil)
 if Duel.SendtoHand(sg,nil,REASON_EFFECT)==0 then return end
 Duel.ConfirmCards(1-tp,sg)
 Duel.BreakEffect()
 local hg=Duel.GetMatchingGroup(Card.IsAbleToGrave,1-tp,LOCATION_HAND,0,nil)
  if #hg>0 then
   Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TOGRAVE)
   Duel.SendtoGrave(hg:Select(1-tp,1,1,nil),REASON_EFFECT)
  end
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
