local s,id=GetID()
local cpu=99980010
function s.initial_effect(c)
 -- Always treated as the corresponding CPU, without changing the original name.
 local n=Effect.CreateEffect(c)
 n:SetType(EFFECT_TYPE_SINGLE)
 n:SetCode(EFFECT_ADD_CODE)
 n:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 n:SetValue(cpu)
 c:RegisterEffect(n)
 local ns=n:Clone()
 ns:SetCode(EFFECT_ADD_SETCODE)
 ns:SetValue(0x1998)
 c:RegisterEffect(ns)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
 e:SetRange(LOCATION_HAND)
 e:SetTarget(s.sptg)
 e:SetOperation(s.spop)
 c:RegisterEffect(e)
 local f=Effect.CreateEffect(c)
 f:SetDescription(aux.Stringid(id,1))
 f:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 f:SetCode(EVENT_SUMMON_SUCCESS)
 f:SetProperty(EFFECT_FLAG_DELAY +EFFECT_FLAG_CARD_TARGET)
 f:SetCategory(CATEGORY_SPECIAL_SUMMON)
 f:SetTarget(s.ntg)
 f:SetOperation(s.nop)
 c:RegisterEffect(f)
 local m=Effect.CreateEffect(c)
 m:SetType(EFFECT_TYPE_FIELD)
 m:SetRange(LOCATION_HAND)
 m:SetCode(EFFECT_EXTRA_MATERIAL)
 m:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 m:SetTargetRange(1,0)
 m:SetOperation(s.extracon)
 m:SetValue(s.extraval)
 c:RegisterEffect(m)
 local r=Effect.CreateEffect(c)
 r:SetDescription(aux.Stringid(id,2))
 r:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
 r:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 r:SetCode(EVENT_TO_GRAVE)
 r:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
 r:SetCountLimit(1,id)
 r:SetCondition(s.rcon)
 r:SetTarget(s.rtg)
 r:SetOperation(s.rop)
 c:RegisterEffect(r)
 local r2=r:Clone()
 r2:SetCode(EVENT_DESTROYED)
 r2:SetCondition(s.dcon)
 c:RegisterEffect(r2)
end
function s.original(c) return c:GetOriginalCode()==cpu end
function s.shuf(c) return s.original(c) and c:IsAbleToDeck() end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.IsExistingMatchingCard(s.shuf,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 or Duel.IsExistingMatchingCard(s.shuf,tp,LOCATION_MZONE,0,1,nil)) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 local g=Duel.GetMatchingGroup(s.shuf,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,nil)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then g:Match(Card.IsLocation,nil,LOCATION_MZONE) end
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 if Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_DECK) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function s.extracon(c,e,tp,sg,mg,lc,og,chk)
 return (sg+mg):IsExists(function(tc) return tc:IsLocation(LOCATION_MZONE) and tc:IsControler(tp) and tc:IsSetCard(0x998) end,1,nil)
end
function s.extraval(chk,st,e,...)
 if chk~=0 then return end
 local tp,sc=...
 if st==SUMMON_TYPE_LINK and sc:IsSetCard(0x998) then return Group.FromCards(e:GetHandler()) end
 return Group.CreateGroup()
end
function s.rcon(e,tp)
 local c=e:GetHandler()
 return c:IsPreviousLocation(LOCATION_HAND+LOCATION_MZONE) and c:IsReason(REASON_LINK) and c:GetReasonCard() and c:GetReasonCard():IsSetCard(0x998)
end
function s.dcon(e,tp)
 local c=e:GetHandler()
 return c:IsPreviousLocation(LOCATION_MZONE) and c:IsReason(REASON_BATTLE+REASON_EFFECT) and c:GetReasonPlayer()==1-tp
end
function s.thfilter(c) return s.original(c) and c:IsAbleToHand() end
function s.rtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function s.rop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
function s.nfilter(c,e,tp) return c:IsSetCard(0x998) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.ntg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.nfilter(chkc,e,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.nfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectTarget(tp,s.nfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
function s.nop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
end
