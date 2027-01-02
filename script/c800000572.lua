--Princess of the Labrynth
--Original design: Slacker Magician; English implementation: Maren Vale
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_TO_GRAVE)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetRange(LOCATION_HAND)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetCountLimit(1,id)
 e:SetCondition(s.grcon)
 e:SetTarget(s.sptg)
 e:SetOperation(s.spop)
 c:RegisterEffect(e)
 local e2=e:Clone()
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_CHAINING)
 e2:SetProperty(0)
 e2:SetCondition(s.chaincon)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCondition(s.procon)
 e3:SetValue(aux.tgoval)
 c:RegisterEffect(e3)
 local e4=e3:Clone()
 e4:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e4:SetValue(function(e,re,tp) return tp==1-e:GetHandlerPlayer() end)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetDescription(aux.Stringid(id,1))
 e5:SetType(EFFECT_TYPE_QUICK_O)
 e5:SetCode(EVENT_ATTACK_ANNOUNCE)
 e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e5:SetRange(LOCATION_MZONE)
 e5:SetCountLimit(1,{id,1})
 e5:SetTarget(s.cptg)
 e5:SetOperation(s.cpop)
 c:RegisterEffect(e5)
 local e6=e5:Clone()
 e6:SetCode(EVENT_CHAINING)
 e6:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp end)
 c:RegisterEffect(e6)
end
s.listed_series={SET_LABRYNTH}
function s.grfilter(c,tp) return c:IsNormalTrap() and c:IsLocation(LOCATION_GRAVE) and c:IsControler(tp) end
function s.grcon(e,tp,eg) return eg:IsExists(s.grfilter,1,nil,tp) end
function s.chaincon(e,tp,eg,ep,ev,re,r,rp)
 if rp~=1-tp or ev<2 then return false end
 local pr,pp=Duel.GetChainInfo(ev-1,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER)
 return pp==tp and pr and pr:GetHandler():IsSetCard(SET_LABRYNTH)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_HAND)
end
function s.protect(e,ch)
 local re,p=Duel.GetChainInfo(ch,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER)
 return p==e:GetHandlerPlayer() and re and re:GetHandler():IsSetCard(SET_LABRYNTH)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_INACTIVATE)
 e1:SetValue(s.protect)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_CANNOT_DISEFFECT)
 Duel.RegisterEffect(e2,tp)
end
function s.procon(e) return Duel.IsExistingMatchingCard(Card.IsFacedown,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil) end
function s.cpfilter(c) return c:IsNormalTrap() and c:IsSetCard(SET_LABRYNTH) and c:CheckActivateEffect(false,true,false)~=nil end
function s.cptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.cpfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.cpfilter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.cpfilter,tp,LOCATION_GRAVE,0,1,1,nil)
end
function s.cpop(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) then return end
 local te,ceg,cep,cev,cre,cr,crp=tc:CheckActivateEffect(false,true,true)
 if not te then return end
 local tg,op=te:GetTarget(),te:GetOperation()
 -- Keep original event arguments for event-bound Traps, e.g. Farewelcome.
 ceg=ceg or eg or Group.CreateGroup()
 cep=cep or ep;cev=cev or ev;cre=cre or re;cr=cr or r;crp=crp or rp
 if tg then tg(te,tp,ceg,cep,cev,cre,cr,crp,1) end
 tc:CreateEffectRelation(te)
 local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
 if g then for etc in aux.Next(g) do etc:CreateEffectRelation(te) end end
 if op then op(te,tp,ceg,cep,cev,cre,cr,crp) end
 tc:ReleaseEffectRelation(te)
 if g then for etc in aux.Next(g) do etc:ReleaseEffectRelation(te) end end
end
